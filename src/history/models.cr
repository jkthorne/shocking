module Shocking::History
  struct BatteryRecord
    property id : Int64
    property timestamp : Time
    property percent : Int32
    property state : String
    property rate_mw : Int64

    def initialize(
      @id : Int64 = 0,
      @timestamp : Time = Time.utc,
      @percent : Int32 = 0,
      @state : String = "Unknown",
      @rate_mw : Int64 = 0
    )
    end
  end
end
