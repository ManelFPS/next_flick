class MessagesController < ApplicationController
  def create
    @chat = current_user.chats
                        .joins(:list)
                        .where(lists: { user_id: current_user.id })
                        .find(params[:chat_id])
    @message = @chat.messages.build(message_params)
    @message.role = "user"

    if @message.save
      @assistant_message = add_assistant_reply
      respond_with_messages
    else
      respond_with_invalid_message
    end
  end

  private

  def respond_with_messages
    @movies = @chat.list.movies.alphabetically.to_a

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to chat_path(@chat), status: :see_other, alert: @reply_error }
    end
  end

  def respond_with_invalid_message
    respond_to do |format|
      format.turbo_stream { render :create, status: :unprocessable_entity }

      format.html do
        @list = @chat.list
        @messages = @chat.messages.order(:created_at)
        @movies = @list.movies.alphabetically.to_a
        render "chats/show", status: :unprocessable_entity
      end
    end
  end

  def add_assistant_reply
    reply = @chat.ai_reply(@message)
    @chat.messages.create!(role: "assistant", content: reply)
  rescue RubyLLM::Error => e
    Rails.logger.error("AI reply failed: #{e.message}")
    @reply_error = "The assistant couldn't finish responding. Check your list before trying again."
    nil
  end

  def message_params
    params.require(:message).permit(:content)
  end
end
