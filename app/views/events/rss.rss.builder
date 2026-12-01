# frozen_string_literal: true

xml.instruct! :xml, version: '1.0'
xml.rss version: '2.0', 'xmlns:media' => 'http://search.yahoo.com/mrss/', 'xmlns:event' => 'http://samfundet.no/rss/event/' do
  xml.channel do
    xml.title t('events.rss_title')
    xml.description t('events.rss_title')

    @events.sort_by(&:start_time).each do |event|
      xml.item do
        image = event.image_or_default
        image_url = asset_url(image.url(:large)).to_s
        mime_type = MIME::Types.type_for(image_url.split('?').first)
                               .find { |t| t.content_type.start_with?('image/') }&.content_type
        mime_type ||= image.content_type.presence

        xml.title event.title
        xml.link event_url(event)
        if mime_type
          xml.enclosure url: image_url, type: mime_type, length: 0
          xml.media :content, url: image_url, type: mime_type
        end
        xml.location event.area_title
        xml.agelimit t("events.#{event.age_limit}")
        xml.prices do
          event.price_groups.each do |pg|
            xml.price rel: pg.name, amount: pg.price, currency: :NOK
          end
        end
        xml.description event.short_description
        xml.body event.long_description
        xml.guid event_url(event)
        xml.category t("events.#{event.event_type}")
        xml.pubDate event.start_time.to_formatted_s(:rfc822)
        xml.event :endDate, event.end_time.to_formatted_s(:rfc822)
      end
    end
  end
end
