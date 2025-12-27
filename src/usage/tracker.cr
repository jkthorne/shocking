module Shocking::Usage
  module Tracker
    extend self

    @@previous_stats = {} of Int32 => {utime: Int64, stime: Int64, time: Time}
    @@hz : Int64 = 100

    def snapshot : Array(ProcessInfo)
      processes = [] of ProcessInfo

      Dir.children("/proc").each do |entry|
        next unless entry.to_i? # Skip non-numeric entries

        pid = entry.to_i
        info = read_process(pid)
        processes << info if info
      end

      processes.sort.first(20)
    end

    private def read_process(pid : Int32) : ProcessInfo?
      stat_path = "/proc/#{pid}/stat"
      return nil unless File.exists?(stat_path)

      stat_content = File.read(stat_path)

      # Parse stat file - format: pid (comm) state ...
      # comm can contain spaces and parentheses, so we need to find the last ')'
      return nil unless stat_content.includes?(')')

      last_paren = stat_content.rindex(')')
      return nil unless last_paren

      comm_start = stat_content.index('(')
      return nil unless comm_start

      name = stat_content[(comm_start + 1)...last_paren]
      rest = stat_content[(last_paren + 2)..]
      fields = rest.split

      return nil if fields.size < 20

      state = fields[0][0]
      utime = fields[11].to_i64 rescue 0_i64
      stime = fields[12].to_i64 rescue 0_i64
      rss = fields[21].to_i64 rescue 0_i64

      cpu_percent = calculate_cpu_percent(pid, utime, stime)

      # RSS is in pages, convert to KB (assuming 4KB pages)
      memory_kb = rss * 4

      ProcessInfo.new(
        pid: pid,
        name: name,
        cpu_percent: cpu_percent,
        memory_kb: memory_kb,
        state: state
      )
    rescue
      nil
    end

    private def calculate_cpu_percent(pid : Int32, utime : Int64, stime : Int64) : Float64
      now = Time.utc
      total_time = utime + stime

      prev = @@previous_stats[pid]?

      if prev
        time_diff = (now - prev[:time]).total_seconds
        if time_diff > 0
          cpu_diff = total_time - (prev[:utime] + prev[:stime])
          percent = (cpu_diff.to_f / (@@hz * time_diff)) * 100.0
          @@previous_stats[pid] = {utime: utime, stime: stime, time: now}
          return percent.clamp(0.0, 100.0)
        end
      end

      @@previous_stats[pid] = {utime: utime, stime: stime, time: now}
      0.0
    end

    # Clean up stale entries periodically
    def cleanup_stale(max_age : Time::Span = 60.seconds)
      now = Time.utc
      @@previous_stats.reject! { |_, v| (now - v[:time]) > max_age }
    end
  end
end
