module Shocking::Policy
  enum Profile
    PowerSaver
    Balanced
    Performance

    def to_s : String
      case self
      when PowerSaver  then "power-saver"
      when Balanced    then "balanced"
      when Performance then "performance"
      end
    end

    def self.from_string(s : String) : Profile
      case s.downcase.strip
      when "power-saver"  then PowerSaver
      when "balanced"     then Balanced
      when "performance"  then Performance
      else                     Balanced
      end
    end

    def description : String
      case self
      when PowerSaver  then "Maximum battery life, reduced performance"
      when Balanced    then "Balance between performance and battery"
      when Performance then "Maximum performance, higher power usage"
      end
    end

    def icon : String
      case self
      when PowerSaver  then "[Leaf]"
      when Balanced    then "[Scale]"
      when Performance then "[Bolt]"
      end
    end
  end
end
