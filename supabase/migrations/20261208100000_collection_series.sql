-- Series: collections that share a name across categories.
--
-- FLUX in Tapware, FLUX in Showers and FLUX in Accessories are three
-- collections of one series. A collection page shows the rest of its series
-- under "Complete the FLUX look", a few products from each.
--
-- A collection's series is its name unless staff set another, so the
-- grouped catalogue links up with nothing to fill in, and a near-duplicate
-- name (ALCO beside ALCOVE) is fixed by setting one field. Series are
-- matched the way collections are grouped: case, spacing and punctuation
-- do not count.

alter table public.collections
  add column series text not null default '' check (char_length(series) <= 80);

comment on column public.collections.series is
  'The series it belongs to across categories. Empty means its name.';

-- The other collections of a collection's series, each with how many
-- products it has on the site and the first few of them, in menu order.
-- Only what a light card shows is returned, not whole product snapshots.
-- Null when the collection does not exist.
create function public.collection_series(p_category text, p_slug text, p_limit int default 4) returns jsonb
language sql stable security invoker set search_path = '' as $$
  with me as (
    select c.id,
           coalesce(nullif(btrim(c.series), ''), c.name) as series
      from public.collections c
      join public.published_categories pc on pc.category_id = c.category_id and pc.slug = p_category
     where c.slug = p_slug
  )
  select jsonb_build_object(
    'series', me.series,
    'groups', coalesce((
      select jsonb_agg(g.grp order by g.category_position, g.name)
        from (
          select jsonb_build_object(
                   'slug', c.slug,
                   'name', c.name,
                   'categorySlug', pc.slug,
                   'categoryName', pc.snapshot ->> 'name',
                   'count', ps.total,
                   'products', ps.products
                 ) as grp,
                 pc.position as category_position,
                 c.name
            from public.collections c
            join public.published_categories pc on pc.category_id = c.category_id and pc.status = 'active'
            join lateral (
              select count(*) as total,
                     jsonb_agg(x.item order by x.n) filter (where x.n <= greatest(p_limit, 0)) as products
                from (
                  select jsonb_build_object(
                           'slug', pp.slug,
                           'sku', pp.sku,
                           'type', pp.snapshot -> 'type' ->> 'name',
                           'image', pp.snapshot -> 'image'
                         ) as item,
                         row_number() over (order by pp.position, pp.name collate public.natural_ci, pp.sku) as n
                    from public.published_products pp
                   where pp.collection_id = c.id and pp.status = 'active'
                ) x
            ) ps on ps.total > 0
           where c.id <> me.id
             and public.collection_slug(coalesce(nullif(btrim(c.series), ''), c.name))
               = public.collection_slug(me.series)
        ) g
    ), '[]'::jsonb)
  )
  from me;
$$;

grant execute on function public.collection_series(text, text, int) to anon, authenticated;
