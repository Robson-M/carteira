class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  private

  # Usado no reject_if dos nested attributes: ignora linhas novas deixadas sem nome
  # no formulário (registros existentes nunca são descartados).
  def blank_new_row?(attributes)
    attributes["id"].blank? && attributes["name"].blank?
  end
end
