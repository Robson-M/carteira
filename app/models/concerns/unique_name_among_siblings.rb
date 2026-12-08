# Garante nome único (sem diferenciar maiúsculas/minúsculas) entre os "irmãos"
# do mesmo pai — categorias da mesma carteira, ativos da mesma categoria.
#
# Compara com os registros em memória do pai, para pegar duplicados enviados
# juntos num nested form antes de chegar ao índice único do banco.
module UniqueNameAmongSiblings
  extend ActiveSupport::Concern

  class_methods do
    def validates_name_unique_among_siblings(parent:, siblings:)
      validate do
        owner = public_send(parent)
        next if name.blank? || owner.nil? || marked_for_destruction?
        next unless new_record? || will_save_change_to_name?

        duplicate = owner.public_send(siblings).any? do |other|
          !other.equal?(self) && !other.marked_for_destruction? && other.name.to_s.casecmp?(name)
        end
        errors.add(:name, :taken, value: name) if duplicate
      end
    end
  end
end
