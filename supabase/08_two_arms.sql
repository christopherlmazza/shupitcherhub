-- SHUpitcherhub update 8: two-way pitchers.
-- A pitcher who throws with both arms gets a second roster record for his other arm (profile.armOf = his main id).
-- His one login can see and log both. Everything else about access stays the same.

create or replace function public.my_athlete_ids() returns setof text
language sql stable security definer set search_path = public as $$
  with me as (select id from public.athletes where lower(email) = lower(auth.jwt() ->> 'email'))
  select id from me
  union
  select a.id from public.athletes a join me on a.profile->>'armOf' = me.id;
$$;
grant execute on function public.my_athlete_ids() to authenticated;

drop policy if exists athletes_read on public.athletes;
create policy athletes_read on public.athletes for select to authenticated using (public.is_coach() or id in (select public.my_athlete_ids()));

drop policy if exists programs_read on public.programs;
create policy programs_read on public.programs for select to authenticated using (public.is_coach() or athlete_id in (select public.my_athlete_ids()));
drop policy if exists programs_athlete_update on public.programs;
create policy programs_athlete_update on public.programs for update to authenticated using (athlete_id in (select public.my_athlete_ids())) with check (athlete_id in (select public.my_athlete_ids()));
drop policy if exists programs_athlete_insert on public.programs;
create policy programs_athlete_insert on public.programs for insert to authenticated with check (athlete_id in (select public.my_athlete_ids()));

drop policy if exists logs_read on public.logs;
create policy logs_read on public.logs for select to authenticated using (public.is_coach() or athlete_id in (select public.my_athlete_ids()));
drop policy if exists logs_insert on public.logs;
create policy logs_insert on public.logs for insert to authenticated with check (public.is_coach() or athlete_id in (select public.my_athlete_ids()));
drop policy if exists logs_update on public.logs;
create policy logs_update on public.logs for update to authenticated using (public.is_coach() or athlete_id in (select public.my_athlete_ids())) with check (public.is_coach() or athlete_id in (select public.my_athlete_ids()));

drop policy if exists videos_read on public.videos;
create policy videos_read on public.videos for select to authenticated using (public.is_coach() or athlete_id in (select public.my_athlete_ids()));
drop policy if exists videos_insert on public.videos;
create policy videos_insert on public.videos for insert to authenticated with check (public.is_coach() or athlete_id in (select public.my_athlete_ids()));
drop policy if exists videos_update on public.videos;
create policy videos_update on public.videos for update to authenticated using (public.is_coach() or athlete_id in (select public.my_athlete_ids())) with check (public.is_coach() or athlete_id in (select public.my_athlete_ids()));
drop policy if exists videos_delete on public.videos;
create policy videos_delete on public.videos for delete to authenticated using (public.is_coach() or athlete_id in (select public.my_athlete_ids()));

drop policy if exists shu_videos_read on storage.objects;
create policy shu_videos_read on storage.objects for select to authenticated using (bucket_id = 'videos' and (public.is_coach() or (storage.foldername(name))[1] in (select public.my_athlete_ids())));
drop policy if exists shu_videos_insert on storage.objects;
create policy shu_videos_insert on storage.objects for insert to authenticated with check (bucket_id = 'videos' and (public.is_coach() or (storage.foldername(name))[1] in (select public.my_athlete_ids())));
drop policy if exists shu_videos_delete on storage.objects;
create policy shu_videos_delete on storage.objects for delete to authenticated using (bucket_id = 'videos' and (public.is_coach() or (storage.foldername(name))[1] in (select public.my_athlete_ids())));
