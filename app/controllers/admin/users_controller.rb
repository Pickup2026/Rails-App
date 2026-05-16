# frozen_string_literal: true

module Admin
  class UsersController < Admin::BaseController
    before_action :set_user, only: %i[edit update destroy]
    before_action :ensure_modal_frame_request, only: %i[new edit]

    def index
      @q = Core::User.admin.ransack(params[:query])
      @pagy, @users = pagy(@q.result(distinct: true).order(created_at: :desc))
    end

    def new
      @user = Core::User.new
    end

    def create
      @user = Core::User.new(permitted_params)

      if Admin::Users::Create.new(@user).call
        respond_to do |format|
          format.html { redirect_to admin_users_path }
          format.turbo_stream
        end
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if Admin::Users::Update.new(@user, permitted_params.to_h).call
        respond_to do |format|
          format.html { redirect_to admin_users_path }
          format.turbo_stream
        end
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @user.id == current_user.id
        head :forbidden
        return
      end

      Admin::Users::Revoke.new(@user).call
      redirect_to admin_users_path
    end

    private

    def set_user
      @user = Core::User.find(params[:id])
    end

    def ensure_modal_frame_request
      redirect_to admin_users_path unless turbo_frame_request?
    end

    def permitted_params
      params.require(:core_user).permit(:first_name, :last_name, :email, :password)
    end
  end
end
