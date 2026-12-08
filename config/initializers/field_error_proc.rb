# Por padrão o Rails envolve campos inválidos num <div class="field_with_errors">,
# o que quebra o layout em grid. Aqui só marcamos o próprio campo com aria-invalid.
ActionView::Base.field_error_proc = proc do |html_tag, _instance|
  if html_tag.to_s.start_with?("<input", "<textarea", "<select")
    html_tag.to_s.sub(/\A<(input|textarea|select)/, '<\1 aria-invalid="true"').html_safe
  else
    html_tag
  end
end
