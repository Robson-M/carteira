module ApplicationHelper
  def brl(value)
    number_to_currency(value || 0)
  end

  def percent(value)
    number_to_percentage(value || 0, precision: 2, strip_insignificant_zeros: true)
  end

  def result_class(value)
    if value.positive? then "positive"
    elsif value.negative? then "negative"
    end
  end

  # Aviso quando a soma dos percentuais alvo não fecha 100%.
  def percentage_warning(sum, label)
    return if sum.zero? || sum == 100

    tag.p("Soma dos % #{label}: #{percent(sum)} (deveria ser 100%)", class: "percentage_warning")
  end
end
