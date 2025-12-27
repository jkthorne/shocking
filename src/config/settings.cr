require "toml"

module Shocking::Config
  class Settings
    property refresh_interval : Int32
    property battery_name : String
    property theme : String
    property show_history : Bool
    property history_minutes : Int32

    DEFAULT_CONFIG = <<-TOML
    # Shocking Battery Monitor Configuration

    # Refresh interval in seconds
    refresh_interval = 5

    # Battery name (leave empty for auto-detect)
    battery_name = ""

    # Color theme: "default", "minimal", "colorful"
    theme = "default"

    # Show history panel
    show_history = true

    # History duration in minutes
    history_minutes = 60
    TOML

    def initialize(
      @refresh_interval : Int32 = 5,
      @battery_name : String = "",
      @theme : String = "default",
      @show_history : Bool = true,
      @history_minutes : Int32 = 60
    )
    end

    def self.load : Settings
      config_path = config_file_path

      unless File.exists?(config_path)
        create_default_config(config_path)
      end

      parse(File.read(config_path))
    rescue ex
      # Return defaults on any error
      Settings.new
    end

    def self.parse(content : String) : Settings
      toml = TOML.parse(content)

      Settings.new(
        refresh_interval: toml["refresh_interval"]?.try(&.as_i) || 5,
        battery_name: toml["battery_name"]?.try(&.as_s) || "",
        theme: toml["theme"]?.try(&.as_s) || "default",
        show_history: toml["show_history"]?.try(&.as_bool) || true,
        history_minutes: toml["history_minutes"]?.try(&.as_i) || 60
      )
    end

    def self.config_file_path : String
      config_dir = Path.home / ".config" / "shocking"
      Dir.mkdir_p(config_dir.to_s) unless Dir.exists?(config_dir.to_s)
      (config_dir / "config.toml").to_s
    end

    def self.create_default_config(path : String)
      File.write(path, DEFAULT_CONFIG)
    end

    def save
      File.write(Settings.config_file_path, to_toml)
    end

    def to_toml : String
      String.build do |str|
        str << "# Shocking Battery Monitor Configuration\n\n"
        str << "refresh_interval = #{@refresh_interval}\n"
        str << "battery_name = \"#{@battery_name}\"\n"
        str << "theme = \"#{@theme}\"\n"
        str << "show_history = #{@show_history}\n"
        str << "history_minutes = #{@history_minutes}\n"
      end
    end
  end
end
