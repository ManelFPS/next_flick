class MakeChatsUniquePerList < ActiveRecord::Migration[8.1]
  def change
    remove_index :chats, :list_id
    add_index :chats, :list_id, unique: true
  end
end
