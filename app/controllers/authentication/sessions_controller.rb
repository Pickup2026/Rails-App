module Authentication
  class SessionsController < ApplicationController
    layout "authentication"

    skip_before_action :require_login, raise: false
    # TODO: Sorcery brute_force submodule — activar para protección contra fuerza bruta

    def new
    end

    def create
      user = Authentication::Login.new(session_params[:email], session_params[:password]).call

      if user
        auto_login(user)
        redirect_to root_path
      else
        flash.now[:alert] = "Email o contraseña incorrectos."
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      logout
      redirect_to new_authentication_session_path
    end

    private

    def session_params
      params.require(:session).permit(:email, :password)
    end
  end
end
