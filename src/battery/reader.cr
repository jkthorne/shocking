module Shocking::Battery
  class Reader
    POWER_SUPPLY_PATH = "/sys/class/power_supply"

    property battery_name : String

    def initialize(@battery_name : String = "")
      @battery_name = detect_battery if @battery_name.empty?
    end

    def read : Status
      base = "#{POWER_SUPPLY_PATH}/#{@battery_name}"

      percent = read_file("#{base}/capacity").to_i rescue 0
      state = read_file("#{base}/status")
      health = read_file("#{base}/health") rescue "Unknown"
      rate_mw = read_file("#{base}/power_now").to_i64 rescue 0_i64
      voltage_uv = read_file("#{base}/voltage_now").to_i64 rescue 0_i64
      energy_now = read_file("#{base}/energy_now").to_i64 rescue 0_i64

      time_remaining = calculate_time_remaining(state, energy_now, rate_mw)

      Status.new(
        percent: percent,
        state: state,
        health: health,
        rate_mw: rate_mw,
        voltage_uv: voltage_uv,
        time_remaining: time_remaining
      )
    end

    private def detect_battery : String
      Dir.children(POWER_SUPPLY_PATH).each do |name|
        type_file = "#{POWER_SUPPLY_PATH}/#{name}/type"
        if File.exists?(type_file)
          type = File.read(type_file).strip
          return name if type == "Battery"
        end
      end
      "BAT0"
    end

    private def read_file(path : String) : String
      File.read(path).strip
    rescue
      ""
    end

    private def calculate_time_remaining(state : String, energy_now : Int64, rate_mw : Int64) : String
      return "N/A" if rate_mw == 0

      hours = energy_now.to_f / rate_mw.to_f

      case state
      when "Discharging"
        format_time(hours, "remaining")
      when "Charging"
        format_time(hours, "to full")
      else
        "N/A"
      end
    end

    private def format_time(hours : Float64, suffix : String) : String
      return "N/A" if hours.nan? || hours.infinite?

      h = hours.to_i
      m = ((hours - h) * 60).to_i

      "#{h}h #{m}m #{suffix}"
    end
  end
end
