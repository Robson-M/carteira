# Ícones SVG inline (herdam a cor do texto via currentColor).
module IconsHelper
  ICONS = {
    # 6 pontinhos: 2 colunas x 3 linhas
    grip: <<~SVG,
      <circle cx="5" cy="3" r="1.5"/><circle cx="11" cy="3" r="1.5"/>
      <circle cx="5" cy="8" r="1.5"/><circle cx="11" cy="8" r="1.5"/>
      <circle cx="5" cy="13" r="1.5"/><circle cx="11" cy="13" r="1.5"/>
    SVG
    trash: <<~SVG,
      <path fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"
            d="M2.5 4h11M6 4V2.5h4V4M4 4l.7 9.5h6.6L12 4M6.6 6.5v4.5M9.4 6.5v4.5"/>
    SVG
    undo: <<~SVG,
      <path fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"
            d="M4 6.5h6a3.5 3.5 0 0 1 0 7H6M4 6.5 6.5 4M4 6.5 6.5 9"/>
    SVG
    arrow_left: <<~SVG,
      <path fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"
            d="M13 8H3M7.5 3.5 3 8l4.5 4.5"/>
    SVG
    chart: <<~SVG,
      <path fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"
            d="M2.5 13.5h11M4.5 11V8M8 11V4.5M11.5 11V6.5"/>
    SVG
    list: <<~SVG,
      <path fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"
            d="M6 4h7.5M6 8h7.5M6 12h7.5M2.5 4h.5M2.5 8h.5M2.5 12h.5"/>
    SVG
    close: <<~SVG,
      <path fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" d="M4 4l8 8M12 4l-8 8"/>
    SVG
    plus: <<~SVG
      <path fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" d="M8 3v10M3 8h10"/>
    SVG
  }.freeze

  def icon(name, css_class: nil)
    tag.svg(ICONS.fetch(name).html_safe, class: [ "icon", "icon_#{name}", css_class ],
            viewBox: "0 0 16 16", fill: "currentColor", aria: { hidden: true })
  end
end
