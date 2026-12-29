# frozen_string_literal: true

require "tempfile"

RSpec.describe Rsstsvop do
  it "has a version number" do
    expect(Rsstsvop::VERSION).not_to be_nil
  end

  describe Rsstsvop::Rsstsvop do
    it "reads UTF-8 lines without the BOM and keeps an unterminated last line" do
      Tempfile.create("tickets") do |file|
        file.write("\uFEFFid\ttitle\r\n1\t東京\n\n2\t大阪")
        file.flush
        reader = described_class.new("fname" => file.path)

        expect(reader.read_from_file_to_array).to equal(reader)
        expect(reader.content_array).to eq(["id\ttitle", "1\t東京", "", "2\t大阪"])
      end
    end

    it "replaces previous lines when reading an empty file" do
      Tempfile.create("tickets") do |file|
        file.write("header\n")
        file.flush
        reader = described_class.new("fname" => file.path)
        expect(reader.read_from_file_to_array.content_array).to eq(["header"])

        file.truncate(0)
        expect(reader.read_from_file_to_array.content_array).to be_empty
      end
    end
  end
end
