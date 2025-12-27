require "crysterm"

module Shocking::UI
  class PolicyPanel
    property box : Crysterm::Widget::Box
    property current_profile : String

    PROFILES = {
      "power-saver"  => {icon: "Eco", desc: "Maximum battery life"},
      "balanced"     => {icon: "Bal", desc: "Balance performance & battery"},
      "performance"  => {icon: "Prf", desc: "Maximum performance"},
    }

    def initialize(parent : Crysterm::Screen, top, left, width, height)
      @current_profile = Policy::Switcher.current

      @box = Crysterm::Widget::Box.new(
        parent: parent,
        top: top,
        left: left,
        width: width,
        height: height,
        label: " Power Profile "
      )

      @content_box = Crysterm::Widget::Box.new(
        parent: @box,
        top: 1,
        left: 1,
        width: "100%-4",
        height: 7,
        content: render_profiles
      )
    end

    def update(profile : String)
      @current_profile = profile
      @content_box.content = render_profiles
    end

    private def render_profiles : String
      String.build do |str|
        str << "Current: #{@current_profile.upcase}\n\n"
        PROFILES.each_with_index do |(name, info), idx|
          marker = name == @current_profile ? ">" : " "
          str << " #{marker} [#{idx + 1}] #{name}\n"
          str << "       #{info[:desc]}\n"
        end
      end
    end

    @content_box : Crysterm::Widget::Box
  end
end
