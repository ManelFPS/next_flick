class MessagesController < ApplicationController
  def create
    @chat = current_user.chats.find(params[:chat_id])
    @message = @chat.messages.build(message_params)
    @message.role = "user"

    if @message.save
      add_assistant_reply
      redirect_to chat_path(@chat)
    else
      @list = @chat.list
      @messages = @chat.messages.order(:created_at)
      render "chats/show", status: :unprocessable_entity
    end
  end

  private

  def add_assistant_reply
    reply = @chat.ai_reply(@message)
    @chat.messages.create!(role: "assistant", content: reply)
  rescue RubyLLM::Error => e
    Rails.logger.error("AI reply failed: #{e.message}")
    flash[:alert] = "The assistant couldn't answer right now. Please try again."
  end

  def message_params
    params.require(:message).permit(:content)
  end
end
