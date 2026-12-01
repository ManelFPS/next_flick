class UpdateSchemaForTmdb < ActiveRecord::Migration[8.1]
  def change
    add_reference :lists, :user, null: false, foreign_key: true

    add_column :movies, :tmdb_id, :integer
    add_column :movies, :genre_ids, :integer, array: true, default: [], null: false
    add_column :movies, :release_date, :date
    remove_column :movies, :genre, :string
    remove_column :movies, :year, :integer

    add_index :movies, :tmdb_id, unique: true

    add_index :recommendations, [:list_id, :movie_id], unique: true
  end
end
