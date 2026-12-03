class ChatsController < ApplicationController
  def create
    list = current_user.lists.find(params[:list_id])
    chat = current_user.chats.find_or_create_by!(list: list)
    redirect_to chat_path(chat)
  end

  def show
    @chat = current_user.chats.find(params[:id])
    @list = @chat.list
    @messages = @chat.messages.order(:created_at)
    @message = Message.new
    @movies = @list.movies.order(:title, :id).to_a
  end
end
