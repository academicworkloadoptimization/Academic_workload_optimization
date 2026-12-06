const $ = (selector) => document.querySelector(selector);
const year = window.FAIRLOAD_YEAR;
let chart;
async function api(url) { const response=await fetch(url); const body=await response.json(); if(!response.ok) throw new Error(body.error||'Request failed'); return body; }
async function loadFaculty() {
  const people=await api('/api/faculty'); const select=$('#facultySelect');
  for (const person of people) select.add(new Option(person.faculty_name,person.faculty_id));
  const id=window.FAIRLOAD_ROLE==='admin' ? (people[0]?.faculty_id) : window.FAIRLOAD_FACULTY_ID;
  if (window.FAIRLOAD_ROLE==='admin' && id) select.value=id;
  if (id) await loadPerson(id);
  else { $('#tasks').textContent='No faculty member is available.'; }
}
async function loadPerson(id) {
  const [tasks,analytics]=await Promise.all([
    api(`/api/faculty/${id}/schedule?academic_year=${encodeURIComponent(year)}`),
    api(`/api/analytics?academic_year=${encodeURIComponent(year)}`)
  ]);
  const own=analytics.find(row=>Number(row.faculty_id)===Number(id));
  $('#personalLoad').textContent=own?`${Number(own.total_workload).toFixed(1)} hours`:'0.0 hours';
  $('#maxLoad').textContent=own?`${Number(own.max_workload).toFixed(1)} hours`:'—';
  $('#remainingCapacity').textContent=own?`${Number(own.remaining_capacity).toFixed(1)} hours`:'—';
  $('#workloadRank').textContent=own?(own.workload_rank ?? '—'):'—';
  $('#departmentAverage').textContent=own?`${Number(own.avg_workload).toFixed(1)} hours`:'—';
  if(chart) chart.destroy();
  chart=new Chart($('#facultyChart'),{type:'bar',data:{labels:['Workload'],datasets:[
    {label:'My load (hours)',data:[own?Number(own.total_workload):0],backgroundColor:'#176b87',borderRadius:6},
    {label:'Department average',data:[own?Number(own.avg_workload):0],backgroundColor:'#d28d35',borderRadius:6}
  ]},options:{responsive:true,maintainAspectRatio:false,scales:{y:{beginAtZero:true,title:{display:true,text:'Hours'}}},plugins:{legend:{position:'bottom'}}}});
  const tbody=$('#tasks'); tbody.replaceChildren();
  if(!tasks.length){const row=tbody.insertRow();const cell=row.insertCell();cell.colSpan=3;cell.className='text-secondary py-4';cell.textContent='No published assignments for this academic year.';return;}
  for(const task of tasks){const row=tbody.insertRow();row.insertCell().textContent=task.task_name;row.insertCell().textContent=task.task_type;row.insertCell().textContent=`${Number(task.workload_hours).toFixed(1)} h`;}
}
if(window.FAIRLOAD_ROLE==='admin') $('#facultySelect').addEventListener('change',event=>loadPerson(event.target.value).catch(e=>alert(e.message)));
loadFaculty().catch(error=>{$('#tasks').textContent=error.message;});
