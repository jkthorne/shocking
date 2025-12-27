require "crysterm"

module Shocking::UI
  class UsagePanel
    property box : Crysterm::Widget::Box
    property table : Crysterm::Widget::Box

    def initialize(parent : Crysterm::Screen, top, left, width, height)
      @box = Crysterm::Widget::Box.new(
        parent: parent,
        top: top,
        left: left,
        width: width,
        height: height,
        label: " Per-Application Usage "
      )

      # Header
      header = Crysterm::Widget::Box.new(
        parent: @box,
        top: 1,
        left: 1,
        width: "100%-4",
        height: 1,
        content: "  PID      CPU%    Power Est.   Process"
      )

      @table = Crysterm::Widget::Box.new(
        parent: @box,
        top: 2,
        left: 1,
        width: "100%-4",
        height: "100%-4",
        content: "Loading..."
      )
    end

    def update(processes : Array(Usage::ProcessInfo))
      content = String.build do |str|
        processes.first(8).each do |proc|
          power_est = estimate_power(proc.cpu_percent)
          str << sprintf("  %-8d %5.1f%%   %5.2f W      %s\n",
            proc.pid,
            proc.cpu_percent,
            power_est,
            truncate(proc.name, 30)
          )
        end
      end
      @table.content = content
    end

    private def estimate_power(cpu_percent : Float64) : Float64
      # Rough estimation: assume max TDP and scale by CPU usage
      max_tdp = 15.0 # Watts, typical laptop
      (cpu_percent / 100.0) * max_tdp
    end

    private def truncate(str : String, max_len : Int32) : String
      if str.size > max_len
        str[0, max_len - 3] + "..."
      else
        str
      end
    end
  end
end
