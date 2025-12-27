require "./spec_helper"

Spectator.describe Shocking::Battery::Status do
  describe "#initialize" do
    it "creates a status with default values" do
      status = Shocking::Battery::Status.new
      expect(status.percent).to eq(0)
      expect(status.state).to eq("Unknown")
      expect(status.health).to eq("Unknown")
    end

    it "creates a status with custom values" do
      status = Shocking::Battery::Status.new(
        percent: 85,
        state: "Charging",
        health: "Good",
        rate_mw: 15_000_000
      )
      expect(status.percent).to eq(85)
      expect(status.state).to eq("Charging")
      expect(status.health).to eq("Good")
      expect(status.rate_mw).to eq(15_000_000)
    end
  end
end

Spectator.describe Shocking::Battery::Reader do
  describe "#read" do
    it "returns a battery status" do
      reader = Shocking::Battery::Reader.new
      status = reader.read
      expect(status).to be_a(Shocking::Battery::Status)
    end
  end
end
