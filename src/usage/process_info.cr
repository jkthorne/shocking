module Shocking::Usage
  struct ProcessInfo
    property pid : Int32
    property name : String
    property cpu_percent : Float64
    property memory_kb : Int64
    property state : Char

    def initialize(
      @pid : Int32,
      @name : String,
      @cpu_percent : Float64 = 0.0,
      @memory_kb : Int64 = 0,
      @state : Char = 'S'
    )
    end

    def <=>(other : ProcessInfo) : Int32
      (other.cpu_percent <=> @cpu_percent) || 0
    end
  end
end
