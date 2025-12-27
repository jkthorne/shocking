require "./config/settings"
require "./battery/*"
require "./policy/*"
require "./usage/*"
require "./history/*"
require "./ui/*"
require "./app"

module Shocking
  VERSION = "0.1.0"

  def self.run
    config = Config::Settings.load
    app = App.new(config)
    app.run
  end
end

Shocking.run
