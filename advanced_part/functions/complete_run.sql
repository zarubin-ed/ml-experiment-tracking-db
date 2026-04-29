
create function complete_run(
    id integer
)
returns void
language plpgsql
as
$$ begin
-- проверяем, что такой запуск существует
if not exists(
    select 1
    from ml_lab.run r
    where r.run_id = id
)
then
    raise exception 'run with id % is not found', id;
end if;

-- проверяем, что еще не завершен
if exists (
    select 1
    from ml_lab.run
    where run_id = id and status = 'completed'
) then
    raise exception 'run % is already completed', id;
end if;

-- complete
update ml_lab.run
set
    status = 'completed',
    finished_at = now()
where run_id = id
;

end; $$
