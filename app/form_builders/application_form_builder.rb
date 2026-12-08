# Form builder padrão da aplicação (ver ApplicationController).
# Campos numéricos com o valor já formatado: dinheiro sempre com 2 casas
# (100.00) e percentuais/quantidades sem zeros sobrando (35, 20.5, 0.33).
class ApplicationFormBuilder < ActionView::Helpers::FormBuilder
  def money_field(method, options = {})
    number_field(method, { step: 0.01, min: 0, value: format_decimal(method, precision: 2) }.merge(options))
  end

  def decimal_field(method, options = {})
    number_field(method, { step: "any", min: 0, value: format_decimal(method, precision: 4, strip: true) }.merge(options))
  end

  private

  def format_decimal(method, precision:, strip: false)
    raw = object&.public_send("#{method}_before_type_cast")
    value = object&.public_send(method)
    # Mantém o que o usuário digitou quando o valor não é numérico (re-render com erro).
    return raw unless value.is_a?(Numeric)

    @template.number_with_precision(value, precision:, strip_insignificant_zeros: strip,
                                           delimiter: "", separator: ".", locale: :en)
  end
end
