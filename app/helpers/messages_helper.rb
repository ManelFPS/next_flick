module MessagesHelper
  def render_markdown(content)
    html = Kramdown::Document.new(content).to_html

    sanitize(
      html,
      tags: %w[p br strong em b i ul ol li h1 h2 h3 h4 h5 h6
               blockquote code pre hr table thead tbody tr th td],
      attributes: []
    )
  end
end
