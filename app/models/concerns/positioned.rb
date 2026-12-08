# Registro ordenável dentro do pai (coluna integer "position").
# Sem posição informada, o novo registro entra no fim da lista.
module Positioned
  extend ActiveSupport::Concern

  class_methods do
    def positioned_within(parent, siblings:)
      validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

      before_create if: -> { position.zero? } do
        others = public_send(parent).public_send(siblings).reject { |record| record.equal?(self) }
        self.position = (others.map(&:position).max || 0) + 1
      end
    end
  end
end
