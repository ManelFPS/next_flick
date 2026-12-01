class ListsController < ApplicationController
  before_action :set_list, only: %i[show destroy]

  def destroy
    @list.destroy
    redirect_to lists_path, notice: "List deleted.", status: :see_other
  end

  private

  def set_list
    @list = current_user.lists.find(params[:id])
  end
end
