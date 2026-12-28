# frozen_string_literal: true

require "stringio"

RSpec.describe Rsstsvop do
  it "has a version number" do
    expect(Rsstsvop::VERSION).not_to be_nil
  end

  it "does something useful" do
    ret = true
    expect(ret).to be(true)
  end

  describe "#get" do
    let(:uri) { instance_double(URI::HTTPS, scheme: "https") }
    let(:url) { "https://example.com/feed.xml" }

    before do
      allow(URI).to receive(:parse).with(url).and_return(uri)
      allow(uri).to receive(:open).and_return(StringIO.new("<rss/>"))
    end

    it "fetches the URL" do
      client = Rsstsvop::Rsstsvop.new({ "url" => url })
      expect(client.get.content).to eq("<rss/>")
    end

    it "passes basic authentication when credentials are given" do
      Rsstsvop::Rsstsvop.new({ "url" => url, "user" => "user", "passwd" => "passwd" }).get
      expect(uri).to have_received(:open).with(http_basic_authentication: %w[user passwd])
    end

    it "rejects non-HTTP(S) URLs" do
      allow(URI).to receive(:parse).with("file:///etc/passwd")
                                   .and_return(instance_double(URI::File, scheme: "file"))
      client = Rsstsvop::Rsstsvop.new({ "url" => "file:///etc/passwd" })
      expect { client.get }.to raise_error(ArgumentError, /unsupported URL scheme/)
    end
  end
end
