require "crysterm"

module Shocking::UI
  class StatusPanel
    property box : Crysterm::Widget::Box
    property progress : Crysterm::Widget::Box

    def initialize(parent : Crysterm::Screen, top, left, width, height)
      @box = Crysterm::Widget::Box.new(
        parent: parent,
        top: top,
        left: left,
        width: width,
        height: height,
        label: " Battery Status "
      )

      @progress = Crysterm::Widget::Box.new(
        parent: @box,
        top: 1,
        left: 1,
        width: "100%-4",
        height: 1,
        content: ""
      )

      @content_box = Crysterm::Widget::Box.new(
        parent: @box,
        top: 3,
        left: 1,
        width: "100%-4",
        height: 5,
        content: "Loading..."
      )
    end

    def update(status : Battery::Status)
      # Update text-based progress bar
      bar_width = 40
      filled = (status.percent * bar_width / 100).to_i
      empty = bar_width - filled
      bar = "[" + ("█" * filled) + ("░" * empty) + "] #{status.percent}%"
      @progress.content = bar

      # Format status icon
      status_icon = case status.state
                    when "Charging"    then "+"
                    when "Discharging" then "-"
                    when "Full"        then "="
                    else                    "?"
                    end

      # Calculate rate
      rate_watts = status.rate_mw / 1_000_000.0

      # Build content
      content = String.build do |str|
        str << "State:       #{status_icon} #{status.state}\n"
        str << "Charge:      #{status.percent}%\n"
        str << "Health:      #{status.health}\n"
        str << "Rate:        #{rate_watts.round(2)} W\n"
        str << "Time left:   #{status.time_remaining}"
      end

      @content_box.content = content
    end

    @content_box : Crysterm::Widget::Box
  end
end
