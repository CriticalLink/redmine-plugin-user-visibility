module RedminePluginUserVisibility
  # Principal.like, behind every user autocomplete (watchers, mentions,
  # members, zenedit), also matches email addresses, so typing a guessed
  # address confirms whose it is. For viewers who may not see emails, the
  # result is narrowed to rows that match on login or name, as core's own
  # login and name clauses do.
  module PrincipalLikePatch
    def like(q)
      scope = super
      q = q.to_s
      return scope if q.blank? || RedminePluginUserVisibility.sees_all_details?(User.current)

      params = { uv_p: "%#{sanitize_sql_like q}%", uv_s: '\\' }
      sql = "LOWER(#{table_name}.login) LIKE LOWER(:uv_p) ESCAPE :uv_s"
      tokens = q.split(/\s+/).reject(&:blank?)
      if tokens.present?
        names = tokens.map.with_index do |token, index|
          params[:"uv_t#{index}"] = "%#{sanitize_sql_like token}%"
          "(LOWER(#{table_name}.firstname) LIKE LOWER(:uv_t#{index}) ESCAPE :uv_s" \
            " OR LOWER(#{table_name}.lastname) LIKE LOWER(:uv_t#{index}) ESCAPE :uv_s)"
        end
        sql = "#{sql} OR (#{names.join(' AND ')})"
      end
      scope.where(sql, params)
    end
  end
end
