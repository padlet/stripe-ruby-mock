module StripeMock

  class Configuration
    attr_accessor :api_key, :oauth_access_token

    def initialize
      @api_key = nil
      @oauth_access_token = nil
    end
  end

  class << self
    attr_writer :configuration
  end

  def self.configuration
    @configuration ||= Configuration.new
  end

  def self.configure
    yield(configuration)
  end

  def self.toggle_live(toggle, api_key: nil, oauth_access_token: nil)
    if @state != 'ready' && @state != 'live'
      raise "You cannot toggle StripeMock live when it has already started."
    end
    if toggle
      @state = 'live'
      StripeMock.set_default_test_helper_strategy(:live)

      # Set API key from argument, configuration, or environment variable
      key = api_key || configuration.api_key || ENV['STRIPE_TEST_SECRET_KEY']
      Stripe.api_key = key if key

      # Store OAuth token for later use
      token = oauth_access_token || configuration.oauth_access_token || ENV['STRIPE_TEST_OAUTH_ACCESS_TOKEN']
      configuration.oauth_access_token = token if token
    else
      @state = 'ready'
      StripeMock.set_default_test_helper_strategy(:mock)
    end
  end

  def self.oauth_access_token
    configuration.oauth_access_token
  end
end
