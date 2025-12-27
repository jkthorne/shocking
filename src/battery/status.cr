module Shocking::Battery
  struct Status
    property percent : Int32
    property state : String
    property health : String
    property rate_mw : Int64
    property voltage_uv : Int64
    property time_remaining : String

    def initialize(
      @percent : Int32 = 0,
      @state : String = "Unknown",
      @health : String = "Unknown",
      @rate_mw : Int64 = 0,
      @voltage_uv : Int64 = 0,
      @time_remaining : String = "N/A"
    )
    end
  end
end
