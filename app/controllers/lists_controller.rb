class ListsController < ApplicationController
  before_action :set_list, only: %i[show destroy]

  def index
    @lists = current_user.lists
  end

  def show
    @recommendations = @list.recommendations.includes(:movie)
  end

  def new
    @list = List.new
  end

  def create
    @list = current_user.lists.new(list_params)

    if @list.save
      redirect_to list_path(@list)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @list.destroy
    redirect_to lists_path, notice: "List deleted.", status: :see_other
  end

  private

  def set_list
    @list = current_user.lists.find(params[:id])
  end

  def list_params
    params.require(:list).permit(:name, :image_url)
  end
end
