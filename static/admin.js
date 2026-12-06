const $ = (selector) => document.querySelector(selector);
const year = () => $('#academicYear').value.trim();
const department = () => $('#department').value;
let faculty = [], chart;

function notice(message, bad = false) {
  const box = $('#notice'); box.textContent = message; box.className = `alert ${bad ? 'alert-danger' : 'alert-success'}`;
}
async function api(url, options = {}) {
  const response = await fetch(url, {headers: {'Content-Type': 'application/json'}, ...options});
  const body = await response.json();
  if (!response.ok) throw new Error(body.error || 'Request failed');
  return body;
}
async function loadFaculty() {
  faculty = await api(`/api/faculty?department=${encodeURIComponent(department())}`);
}
async function loadAssignments() {
  const items = await api(`/api/schedule/staging?department=${encodeURIComponent(department())}&academic_year=${encodeURIComponent(year())}`);
  const tbody = $('#stagingRows'); tbody.replaceChildren();
  $('#draftCount').textContent = `${items.length} assignment${items.length === 1 ? '' : 's'}`;
  if (!items.length) { const row=tbody.insertRow(); const cell=row.insertCell(); cell.colSpan=6; cell.className='text-secondary py-4 text-center'; cell.textContent='No assignments for this selection.'; return; }
  for (const item of items) {
    const row=tbody.insertRow(); row.insertCell().textContent=item.task_name || item.task_type;
    row.insertCell().textContent=`${Number(item.workload_hours).toFixed(1)} h`;
    row.insertCell().textContent=item.status;
    const taskStatus=row.insertCell(); const badge=document.createElement('span');
    badge.className=`badge ${item.task_status==='Completed'?'text-bg-success':'task-pending'}`;
    badge.textContent=item.task_status==='Completed'?'Completed':'Pending'; taskStatus.append(badge);
    row.insertCell().textContent=item.completed_at?new Date(item.completed_at).toLocaleString():'—';
    const cell=row.insertCell();
    if (item.status !== 'Draft') { cell.textContent=item.faculty_name; continue; }
    const select=document.createElement('select'); select.className='form-select form-select-sm';
    for (const person of faculty) select.add(new Option(person.faculty_name, person.faculty_id, false, Number(person.faculty_id)===Number(item.faculty_id)));
    select.addEventListener('change', async () => {
      try { await api('/api/schedule/override',{method:'POST',body:JSON.stringify({allocation_id:item.allocation_id,faculty_id:Number(select.value)})}); notice('Assignment updated.'); await loadAll(); }
      catch (e) { notice(e.message,true); await loadAll(); }
    }); cell.append(select);
  }
}
async function loadMetrics() {
  const suffix = department()==='All' ? '' : `&department=${encodeURIComponent(department())}`;
  const rows=await api(`/api/analytics?academic_year=${encodeURIComponent(year())}${suffix}`);
  const tbody=$('#metricsRows'); tbody.replaceChildren();
  for (const item of rows) {
    const row=tbody.insertRow(); row.insertCell().textContent=item.faculty_name;
    row.insertCell().textContent=`${Number(item.total_workload).toFixed(1)} h`;
    row.insertCell().textContent=`${Number(item.max_workload).toFixed(1)} h`;
    row.insertCell().textContent=`${Number(item.remaining_capacity).toFixed(1)} h`;
    row.insertCell().textContent=`${Number(item.avg_workload).toFixed(1)} h`;
    const deviation=Number(item.deviation||0), dc=row.insertCell(); dc.textContent=`${deviation>0?'+':''}${deviation.toFixed(1)} h`; dc.className=deviation>0?'text-danger':'text-success';
    row.insertCell().textContent=item.workload_rank ?? '—';
  }
  if (!rows.length) { const row=tbody.insertRow(); const cell=row.insertCell(); cell.colSpan=7; cell.textContent='No workload data for this year.'; cell.className='text-secondary py-3'; }
  if (chart) chart.destroy();
  chart=new Chart($('#equityChart'),{type:'bar',data:{labels:rows.map(x=>x.faculty_name),datasets:[
    {label:'Active workload (hours)',data:rows.map(x=>Number(x.total_workload)),backgroundColor:'#176b87',borderRadius:6},
    {label:'Department average',data:rows.map(x=>Number(x.avg_workload)),type:'line',borderColor:'#d28d35',pointRadius:2}
  ]},options:{responsive:true,maintainAspectRatio:false,scales:{y:{beginAtZero:true,title:{display:true,text:'Hours'}}},plugins:{legend:{position:'bottom'}}}});
}
async function loadAudit() {
  const items=await api('/api/audit-logs'), tbody=$('#auditRows'); tbody.replaceChildren();
  if (!items.length) { const row=tbody.insertRow(); const cell=row.insertCell(); cell.colSpan=6; cell.textContent='No audit events.'; cell.className='text-secondary py-3'; return; }
  for (const item of items) { const row=tbody.insertRow(); row.insertCell().textContent=item.changed_at; row.insertCell().textContent=item.allocation_id; row.insertCell().textContent=item.action_type; row.insertCell().textContent=item.old_hours ?? '—'; row.insertCell().textContent=item.new_hours ?? '—'; row.insertCell().textContent=item.changed_by ?? '—'; }
}
async function loadAll() { await loadFaculty(); await Promise.all([loadAssignments(),loadMetrics(),loadAudit()]); }
$('#generate').addEventListener('click',async()=>{ $('#generate').disabled=true; try { const result=await api('/api/generate-schedule',{method:'POST',body:JSON.stringify({department:department(),academic_year:year()})}); notice(`Generated ${result.assignments} draft assignments.`); await loadAll(); } catch(e) { notice(e.message,true); } finally { $('#generate').disabled=false; } });
$('#publish').addEventListener('click',async()=>{ $('#publish').disabled=true; try { await api('/api/schedule/publish',{method:'POST',body:JSON.stringify({academic_year:year()})}); notice('Schedule published.'); await loadAll(); } catch(e) { notice(e.message,true); } finally { $('#publish').disabled=false; } });
$('#department').addEventListener('change',()=>loadAll().catch(e=>notice(e.message,true)));
loadAll().catch(e=>notice(e.message,true));
