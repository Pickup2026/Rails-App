module Admin
  module Dashboard
    class KpiCardComponent < ViewComponent::Base
      def initialize(kpi:, featured: false)
        @kpi = kpi
        @featured = featured
      end

      private

      attr_reader :kpi, :featured

      def featured?
        @featured
      end

      def delta_positive?
        kpi.delta_percent >= 0
      end

      def delta_class
        delta_positive? ? "kpi-card__delta--positive" : "kpi-card__delta--negative"
      end

      def delta_icon
        delta_positive? ? "trending-up" : "trending-down"
      end

      def area_chart_svg
        data = kpi.sparkline
        width = 100.0
        height = 60.0
        padding = 5.0

        max = data.max.to_f
        min = data.min.to_f
        range = max - min
        range = 1.0 if range.zero?

        points = data.map.with_index do |v, i|
          x = (i.to_f / (data.size - 1)) * width
          y = height - padding - (((v - min) / range) * (height - padding * 2))
          "#{x},#{y}"
        end

        area_points = "0,#{height} #{points.join(' ')} #{width},#{height}"

        line_points = points.join(" ")

        <<~SVG.html_safe
          <svg viewBox="0 0 #{width} #{height}" class="kpi-card__area-svg" preserveAspectRatio="none">
            <defs>
              <linearGradient id="areaGradient" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stop-color="var(--accent)" stop-opacity="0.2"/>
                <stop offset="100%" stop-color="var(--accent)" stop-opacity="0"/>
              </linearGradient>
            </defs>
            <polygon fill="url(#areaGradient)" points="#{area_points}"/>
            <polyline fill="none" stroke="var(--accent)" stroke-width="1.5" points="#{line_points}"/>
            <circle cx="#{points.last.split(',').first}" cy="#{points.last.split(',').last}" r="2.5" fill="var(--accent)"/>
          </svg>
        SVG
      end

      def sparkline_svg
        data = kpi.sparkline
        max = data.max.to_f
        min = data.min.to_f
        range = max - min

        points = data.map.with_index do |v, i|
          x = (i.to_f / (data.size - 1)) * 100
          y = range.zero? ? 15 : 30 - ((v - min) / range) * 25 - 2.5
          "#{x},#{y}"
        end.join(" ")

        <<~SVG.html_safe
          <svg viewBox="0 0 100 30" class="kpi-card__sparkline-svg" preserveAspectRatio="none">
            <polyline fill="none" stroke="currentColor" stroke-width="2" points="#{points}"/>
          </svg>
        SVG
      end
    end
  end
end
