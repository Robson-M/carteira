module StatsHelper
  def stat_tile(label, value, caption: nil, css: nil)
    tag.div(class: "tile") do
      safe_join([
        tag.span(label, class: "tile_label"),
        tag.strong(value, class: [ "tile_value", css ]),
        (tag.span(caption, class: "tile_caption") if caption)
      ].compact)
    end
  end

  def percent_or_dash(value)
    value.nil? ? "—" : percent(value)
  end

  def signed_percent(value)
    return "—" if value.nil?

    "#{"+" if value.positive?}#{percent(value)}"
  end

  # Desvio entre % atual e % alvo: até 2 pontos é considerado ok.
  def deviation_class(deviation)
    return if deviation.nil? || deviation.abs <= 2

    "warning_text"
  end

  # Lista de ativos (Portfolio::Stats::AssetRow) com o detalhe dado pelo bloco.
  def ranking_list(rows, empty:, css: nil, &detail)
    return tag.p(empty, class: "muted") if rows.empty?

    tag.ol(class: "ranking") do
      safe_join(rows.map do |row|
        tag.li do
          safe_join([
            tag.span(row.asset.name, class: "asset_name"),
            tag.span(row.category.name, class: "muted ranking_category"),
            tag.span(detail.call(row), class: [ "ranking_value", css ])
          ])
        end
      end)
    end
  end
end
