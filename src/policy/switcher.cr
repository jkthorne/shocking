module Shocking::Policy
  module Switcher
    extend self

    def current : String
      output = `powerprofilesctl get 2>/dev/null`.strip
      output.empty? ? "balanced" : output
    rescue
      "balanced"
    end

    def set(profile : String) : Bool
      valid_profiles = ["power-saver", "balanced", "performance"]
      return false unless valid_profiles.includes?(profile)

      system("powerprofilesctl set #{profile} 2>/dev/null")
    end

    def set(profile : Profile) : Bool
      set(profile.to_s)
    end

    def available? : Bool
      system("which powerprofilesctl > /dev/null 2>&1")
    end

    def list : Array(String)
      output = `powerprofilesctl list 2>/dev/null`
      profiles = [] of String

      output.each_line do |line|
        if line.includes?(":")
          name = line.split(":").first.strip.lstrip('*').strip
          profiles << name unless name.empty?
        end
      end

      profiles.empty? ? ["balanced"] : profiles
    rescue
      ["balanced"]
    end
  end
end
