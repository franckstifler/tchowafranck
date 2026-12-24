defmodule Blog.Metrics.Referral do
  @moduledoc "Visits per day and per site they came from, such as LinkedIn."
  use Ecto.Schema

  @primary_key false
  schema "referrals" do
    field :date, :date, primary_key: true
    field :source, :string, primary_key: true
    field :counter, :integer, default: 0
  end
end
