class Chat < ApplicationRecord
  MODEL = "gpt-6-luna".freeze

  belongs_to :user
  belongs_to :list
  has_many :messages, dependent: :destroy

  validates :list_id, uniqueness: true

  def ai_reply(user_message)
    llm_chat = RubyLLM.chat(model: MODEL, provider: :openai, assume_model_exists: true)
    llm_chat.with_instructions(system_prompt)

    messages.where("id < ?", user_message.id).order(:id).each do |message|
      llm_chat.add_message(role: message.role.to_sym, content: message.content)
    end

    llm_chat.ask(user_message.content).content
  end

  private

  def system_prompt
    current_movies = list.movies.pluck(:title)
    current_movies_text = current_movies.any? ? current_movies.join(", ") : "none yet"

    <<~PROMPT
      You are a friendly movie recommendation assistant inside an app called NextFlick.
      The user is building a movie list called "#{list.name}".
      Movies already on the list: #{current_movies_text}.
      Recommend movies based on genre, year, rating, plot, themes, mood, directors or actors. Do not recommend movies already on the list.
      Keep replies short, under 120 words. If asked about anything other than movies, politely steer back to movies.
    PROMPT
  end
end
