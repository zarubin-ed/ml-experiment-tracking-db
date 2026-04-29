
create function complete_run(
    id integer
)
returns void
language plpgsql
as
$$ begin


-- complete
update ml_lab.run
set
    status = 'completed',
    finished_at = now()
where run_id = id
;


end; $$
