module Shocking::Battery
  class Monitor
    property reader : Reader
    property interval : Int32
    property running : Bool

    def initialize(@interval : Int32 = 5)
      @reader = Reader.new
      @running = false
    end

    def start(&block : Status -> Nil)
      @running = true

      while @running
        status = @reader.read
        block.call(status)
        sleep @interval.seconds
      end
    end

    def stop
      @running = false
    end
  end
end
