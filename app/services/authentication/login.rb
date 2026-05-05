module Authentication
  class Login
    def initialize(email, password)
      @email = email
      @password = password
    end

    def call
      Core::User.authenticate(@email, @password)
    end

    private

    attr_reader :email, :password
  end
end
