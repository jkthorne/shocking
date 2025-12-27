require "sqlite3"

module Shocking::History
  class Database
    @@instance : Database?

    property db : DB::Database

    def self.instance : Database
      @@instance ||= new
    end

    def initialize(path : String = "")
      if path.empty?
        config_dir = Path.home / ".local" / "share" / "shocking"
        Dir.mkdir_p(config_dir.to_s) unless Dir.exists?(config_dir.to_s)
        path = (config_dir / "history.db").to_s
      end

      @db = DB.open("sqlite3://#{path}")
      setup_tables
    end

    private def setup_tables
      @db.exec <<-SQL
        CREATE TABLE IF NOT EXISTS battery_history (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          timestamp INTEGER NOT NULL,
          percent INTEGER NOT NULL,
          state TEXT NOT NULL,
          rate_mw INTEGER NOT NULL
        )
      SQL

      @db.exec <<-SQL
        CREATE INDEX IF NOT EXISTS idx_timestamp ON battery_history(timestamp)
      SQL
    end

    def log(status : Battery::Status)
      @db.exec(
        "INSERT INTO battery_history (timestamp, percent, state, rate_mw) VALUES (?, ?, ?, ?)",
        Time.utc.to_unix,
        status.percent,
        status.state,
        status.rate_mw
      )

      # Cleanup old records (keep last 7 days)
      cutoff = (Time.utc - 7.days).to_unix
      @db.exec("DELETE FROM battery_history WHERE timestamp < ?", cutoff)
    end

    def recent(minutes : Int32 = 60) : Array(BatteryRecord)
      records = [] of BatteryRecord
      cutoff = (Time.utc - minutes.minutes).to_unix

      @db.query(
        "SELECT id, timestamp, percent, state, rate_mw FROM battery_history WHERE timestamp >= ? ORDER BY timestamp ASC",
        cutoff
      ) do |rs|
        rs.each do
          records << BatteryRecord.new(
            id: rs.read(Int64),
            timestamp: Time.unix(rs.read(Int64)),
            percent: rs.read(Int32),
            state: rs.read(String),
            rate_mw: rs.read(Int64)
          )
        end
      end

      records
    end

    def daily_summary(days : Int32 = 7) : Array(NamedTuple(date: String, avg_percent: Float64, min_percent: Int32, max_percent: Int32))
      summaries = [] of NamedTuple(date: String, avg_percent: Float64, min_percent: Int32, max_percent: Int32)
      cutoff = (Time.utc - days.days).to_unix

      @db.query(<<-SQL, cutoff) do |rs|
        SELECT
          date(timestamp, 'unixepoch') as date,
          AVG(percent) as avg_percent,
          MIN(percent) as min_percent,
          MAX(percent) as max_percent
        FROM battery_history
        WHERE timestamp >= ?
        GROUP BY date(timestamp, 'unixepoch')
        ORDER BY date DESC
      SQL
        rs.each do
          summaries << {
            date:        rs.read(String),
            avg_percent: rs.read(Float64),
            min_percent: rs.read(Int32),
            max_percent: rs.read(Int32),
          }
        end
      end

      summaries
    end

    def close
      @db.close
    end
  end
end
