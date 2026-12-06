const $ = (selector) => document.querySelector(selector);
const year = window.FAIRLOAD_YEAR;
let chart;
async function api(url) { const response=await fetch(url); const body=await response.json(); if(!response.ok) throw new Error(body.error||'Request failed'); return body; }
function refreshWorkloadSummary(tasks, own) {
  const totalHours=tasks.reduce((sum,task)=>sum+Number(task.workload_hours||0),0);
  const completedHours=tasks.reduce((sum,task)=>sum+(task.task_status==='Completed'?Number(task.workload_hours||0):0),0);
  const pendingHours=tasks.reduce((sum,task)=>sum+(task.task_status==='Completed'?0:Number(task.workload_hours||0)),0);
  const average=own?Number(own.avg_workload)||0:0;
  $('#personalLoad').textContent=`${totalHours.toFixed(1)} hours`;
  $('#completedLoad').textContent=`${completedHours.toFixed(1)} hours`;
  $('#pendingLoad').textContent=`${pendingHours.toFixed(1)} hours`;
  if(chart){
    chart.data.datasets[0].data=[totalHours];
    chart.data.datasets[1].data=[completedHours];
    chart.data.datasets[2].data=[pendingHours];
    chart.data.datasets[3].data=[average];
    chart.update();
  }
}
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
  $('#maxLoad').textContent=own?`${Number(own.max_workload).toFixed(1)} hours`:'—';
  $('#remainingCapacity').textContent=own?`${Number(own.remaining_capacity).toFixed(1)} hours`:'—';
  $('#workloadRank').textContent=own?(own.workload_rank ?? '—'):'—';
  $('#departmentAverage').textContent=own?`${Number(own.avg_workload).toFixed(1)} hours`:'—';
  if(chart) chart.destroy();
  chart=new Chart($('#facultyChart'),{type:'bar',data:{labels:['Workload'],datasets:[
    {label:'Total assigned (hours)',data:[0],backgroundColor:'#176b87',borderRadius:6},
    {label:'Completed (hours)',data:[0],backgroundColor:'#16a34a',borderRadius:6},
    {label:'Pending (hours)',data:[0],backgroundColor:'#f59e0b',borderRadius:6},
    {label:'Department average',data:[0],backgroundColor:'#d28d35',borderRadius:6}
  ]},options:{responsive:true,maintainAspectRatio:false,scales:{y:{beginAtZero:true,title:{display:true,text:'Hours'}}},plugins:{legend:{position:'bottom'}}}});
  refreshWorkloadSummary(tasks,own);
  const tbody=$('#tasks'); tbody.replaceChildren();
  if(!tasks.length){const row=tbody.insertRow();const cell=row.insertCell();cell.colSpan=6;cell.className='text-secondary py-4';cell.textContent='No published assignments for this academic year.';return;}
  for(const task of tasks){
    const row=tbody.insertRow(); row.insertCell().textContent=task.task_name; row.insertCell().textContent=task.task_type;
    row.insertCell().textContent=`${Number(task.workload_hours).toFixed(1)} h`;
    const statusCell=row.insertCell();
    const setStatus=(status)=>{const badge=document.createElement('span');badge.className=`badge ${status==='Completed'?'text-bg-success':'task-pending'}`;badge.textContent=status==='Completed'?'Completed':'Pending';statusCell.replaceChildren(badge);};
    const completedCell=row.insertCell();
    const formatDate=value=>value?new Date(value).toLocaleString():'—';
    setStatus(task.task_status);
    completedCell.textContent=formatDate(task.completed_at);
    const actionCell=row.insertCell();
    if(window.FAIRLOAD_ROLE==='faculty' && task.task_status!=='Completed'){
      const button=document.createElement('button'); button.type='button'; button.className='btn btn-sm btn-outline-success'; button.textContent='Mark Completed';
      button.addEventListener('click',async()=>{
        button.disabled=true;
        try{
          const response=await fetch(`/api/faculty/allocations/${task.allocation_id}/complete`,{method:'POST'});
          const result=await response.json(); if(!response.ok) throw new Error(result.error||'Could not complete assignment');
          task.task_status=result.task_status; task.completed_at=result.completed_at; setStatus(task.task_status); completedCell.textContent=formatDate(task.completed_at); actionCell.replaceChildren(); refreshWorkloadSummary(tasks,own);
        }catch(error){button.disabled=false;alert(error.message);}
      }); actionCell.append(button);
    }
  }
}
if(window.FAIRLOAD_ROLE==='admin') $('#facultySelect').addEventListener('change',event=>loadPerson(event.target.value).catch(e=>alert(e.message)));
loadFaculty().catch(error=>{$('#tasks').textContent=error.message;});
