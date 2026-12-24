defmodule Blog.Repo.Migrations.CreateReferrals do
  use Ecto.Migration

  def change do
    create table(:referrals, primary_key: false) do
      add :date, :date, primary_key: true
      add :source, :string, primary_key: true
      add :counter, :integer, default: 0
    end
  end
end
