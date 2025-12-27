require "crysterm"

module Shocking::UI
  class HistoryPanel
    property box : Crysterm::Widget::Box
    property chart : Crysterm::Widget::Box

    SPARK_CHARS = [' ', '▁', '▂', '▃', '▄', '▅', '▆', '▇', '█']

    def initialize(parent : Crysterm::Screen, top, left, width, height)
      @box = Crysterm::Widget::Box.new(
        parent: parent,
        top: top,
        left: left,
        width: width,
        height: height,
        label: " Battery History (Last Hour) "
      )

      @chart = Crysterm::Widget::Box.new(
        parent: @box,
        top: 1,
        left: 1,
        width: "100%-4",
        height: "100%-3",
        content: "Collecting data..."
      )
    end

    def refresh
      history = History::Database.instance.recent(60)
      return if history.empty?

      content = String.build do |str|
        # Sparkline chart
        str << "100% │"
        str << sparkline(history.map(&.percent))
        str << "\n"
        str << "  0% │" << ("─" * [history.size, 60].min) << "\n"
        str << "     └─ 1 hour ago" << (" " * 30) << "now ─┘\n\n"

        # Stats
        avg = history.sum(&.percent) / history.size
        min = history.min_of(&.percent)
        max = history.max_of(&.percent)

        str << sprintf("  Avg: %d%%  Min: %d%%  Max: %d%%  Samples: %d",
          avg, min, max, history.size)
      end

      @chart.content = content
    end

    private def sparkline(values : Array(Int32)) : String
      return "" if values.empty?

      min = values.min
      max = values.max
      range = max - min
      range = 1 if range == 0

      String.build do |str|
        values.each do |val|
          normalized = ((val - min) / range.to_f * 8).round.to_i
          normalized = normalized.clamp(0, 8)
          str << SPARK_CHARS[normalized]
        end
      end
    end
  end
end
