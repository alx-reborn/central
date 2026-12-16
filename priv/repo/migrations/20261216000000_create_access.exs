defmodule Central.Repo.Migrations.CreateAccess do
  use Ecto.Migration

  # Only hashes are stored: reading the database does not let anyone in.
  def change do
    create table(:access, primary_key: false) do
      add :hash, :binary, primary_key: true
      add :kind, :string, null: false
      add :expires_at, :integer
    end
  end
end
