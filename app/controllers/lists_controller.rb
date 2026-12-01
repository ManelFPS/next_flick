class ListsController < ApplicationController
  before_action :set_list, only: :destroy

  def index
    @lists = List.all
  end

  def destroy
    @list.destroy
    redirect_to lists_path, notice: "List deleted.", status: :see_other
  end

  private

  def set_list
    @list = current_user.lists.find(params[:id])
  end
end
