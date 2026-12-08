-- Series: a collection page's "Complete the look" groups.

begin;
select plan(8);

delete from public.published_products;
delete from public.published_categories;
delete from public.redirects;
delete from public.revisions;
delete from public.product_finishes;
delete from public.product_images;
delete from public.products;
delete from public.collections;
delete from public.product_types;
delete from public.categories;
alter table public.staff disable trigger staff_guard_last;
delete from public.staff;
alter table public.staff enable trigger staff_guard_last;

insert into public.staff (email, role) values ('owner@example.test', 'owner');
insert into public.categories (id, slug, name, status, position) values
  ('00000000-0000-0000-0000-00000000c001', 'tapware', 'Tapware', 'active', 0),
  ('00000000-0000-0000-0000-00000000c002', 'showers', 'Showers', 'active', 1),
  ('00000000-0000-0000-0000-00000000c003', 'accessories', 'Accessories', 'active', 2);
insert into public.products (id, sku, slug, name, category_id, status, position) values
  ('00000000-0000-0000-0000-00000000d001', 'T-1', 't-1', 'FLUX',  '00000000-0000-0000-0000-00000000c001', 'draft', 0),
  ('00000000-0000-0000-0000-00000000d002', 'S-1', 's-1', 'Flux',  '00000000-0000-0000-0000-00000000c002', 'draft', 0),
  ('00000000-0000-0000-0000-00000000d003', 'A-1', 'a-1', 'FLUX',  '00000000-0000-0000-0000-00000000c003', 'draft', 0),
  ('00000000-0000-0000-0000-00000000d004', 'A-2', 'a-2', 'FLUX',  '00000000-0000-0000-0000-00000000c003', 'draft', 1),
  ('00000000-0000-0000-0000-00000000d005', 'A-3', 'a-3', 'FLUX',  '00000000-0000-0000-0000-00000000c003', 'draft', 2),
  ('00000000-0000-0000-0000-00000000d006', 'A-4', 'a-4', 'ALCO',  '00000000-0000-0000-0000-00000000c003', 'draft', 3),
  ('00000000-0000-0000-0000-00000000d007', 'S-2', 's-2', 'ARIA',  '00000000-0000-0000-0000-00000000c002', 'draft', 1);

select public.group_into_collections();
select set_config('request.jwt.claims', '{"role":"service_role"}', true);
select public.publish_category(id) from public.categories;
select public.publish_product(id) from public.products;

set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
select is(public.collection_series('tapware', 'flux') ->> 'series', 'FLUX', 'the series is the name when none is set');
select is(
  (select string_agg(g ->> 'categoryName', ',' order by o)
     from jsonb_array_elements(public.collection_series('tapware', 'flux') -> 'groups') with ordinality x(g, o)),
  'Showers,Accessories', 'the other collections of the series, in menu order, without itself');
select is(public.collection_series('tapware', 'flux', 2) -> 'groups' -> 1 ->> 'count', '3', 'a group counts all its live products');
select is(jsonb_array_length(public.collection_series('tapware', 'flux', 2) -> 'groups' -> 1 -> 'products'), 2,
  'but lists only as many as asked for');
select is(public.collection_series('tapware', 'flux', 2) -> 'groups' -> 1 -> 'products' -> 0 ->> 'sku', 'A-1',
  'in catalogue order');
select is(jsonb_array_length(public.collection_series('showers', 'aria') -> 'groups'), 0, 'a series of one has no groups');
select ok(public.collection_series('tapware', 'nothing') is null, 'an unknown collection has no series');
reset role;

-- Staff set a series to link a near-duplicate name.
update public.collections set series = 'flux' where slug = 'alco';
select is(
  (select string_agg(g ->> 'name', ',' order by o)
     from jsonb_array_elements(public.collection_series('tapware', 'flux') -> 'groups') with ordinality x(g, o)),
  'Flux,ALCO,FLUX', 'a collection given the series joins it');

select * from finish();
rollback;
