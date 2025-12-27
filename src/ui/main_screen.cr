require "crysterm"

module Shocking::UI
  class MainScreen
    property screen : Crysterm::Screen
    property config : Config::Settings
    property status_panel : StatusPanel?
    property policy_panel : PolicyPanel?
    property usage_panel : UsagePanel?
    property history_panel : HistoryPanel?

    def initialize(@screen : Crysterm::Screen, @config : Config::Settings)
    end

    def setup
      # Title bar
      title = Crysterm::Widget::Box.new(
        parent: @screen,
        top: 0,
        left: 0,
        width: "100%",
        height: 3,
        content: " SHOCKING - Battery Monitor ",
        align: Tput::AlignFlag::Center
      )

      # Status panel (top left)
      @status_panel = StatusPanel.new(
        parent: @screen,
        top: 3,
        left: 0,
        width: "50%",
        height: 10
      )

      # Policy panel (top right)
      @policy_panel = PolicyPanel.new(
        parent: @screen,
        top: 3,
        left: "50%",
        width: "50%",
        height: 10
      )

      # Usage panel (middle)
      @usage_panel = UsagePanel.new(
        parent: @screen,
        top: 13,
        left: 0,
        width: "100%",
        height: 12
      )

      # History panel (bottom)
      @history_panel = HistoryPanel.new(
        parent: @screen,
        top: 25,
        left: 0,
        width: "100%",
        height: "100%-26"
      )

      # Help bar
      help = Crysterm::Widget::Box.new(
        parent: @screen,
        bottom: 0,
        left: 0,
        width: "100%",
        height: 1,
        content: " [1] Power Saver  [2] Balanced  [3] Performance  [Q] Quit "
      )
    end

    def update_battery(status : Battery::Status)
      @status_panel.try(&.update(status))
      # Log to history
      History::Database.instance.log(status)
      @history_panel.try(&.refresh)
    end

    def update_policy(profile : String)
      @policy_panel.try(&.update(profile))
    end

    def update_usage(processes : Array(Usage::ProcessInfo))
      @usage_panel.try(&.update(processes))
    end
  end
end
