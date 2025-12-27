require "crysterm"

module Shocking
  class App
    property config : Config::Settings
    property screen : Crysterm::Screen?
    property battery_monitor : Battery::Monitor?

    def initialize(@config : Config::Settings)
    end

    def run
      screen = Crysterm::Screen.new
      @screen = screen

      # Set up main layout
      main_screen = UI::MainScreen.new(screen, @config)
      main_screen.setup

      # Start battery monitoring fiber
      @battery_monitor = Battery::Monitor.new(@config.refresh_interval)
      spawn do
        @battery_monitor.not_nil!.start do |status|
          main_screen.update_battery(status)
          screen.render
        end
      end

      # Start usage tracking fiber
      spawn do
        loop do
          processes = Usage::Tracker.snapshot
          main_screen.update_usage(processes)
          screen.render
          sleep @config.refresh_interval.seconds
        end
      end

      # Key bindings
      screen.on(Crysterm::Event::KeyPress) do |event|
        case event.char
        when 'q', 'Q'
          cleanup
          exit
        when '1'
          Policy::Switcher.set("power-saver")
          main_screen.update_policy("power-saver")
          screen.render
        when '2'
          Policy::Switcher.set("balanced")
          main_screen.update_policy("balanced")
          screen.render
        when '3'
          Policy::Switcher.set("performance")
          main_screen.update_policy("performance")
          screen.render
        end

        case event.key
        when Tput::Key::Escape, Tput::Key::CtrlC
          cleanup
          exit
        end
      end

      screen.render
      screen.exec
    end

    private def cleanup
      @battery_monitor.try(&.stop)
      @screen.try(&.destroy)
    end
  end
end
