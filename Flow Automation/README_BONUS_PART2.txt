

HOW TO RUN


Run the complete available flow:

  tclsh main.tcl all

Run individual stages:

  tclsh main.tcl sim       
  tclsh main.tcl bonus      
  tclsh main.tcl bonus_sim 
  tclsh main.tcl synth      
  tclsh main.tcl sta_pre    
  tclsh main.tcl gls        
  tclsh main.tcl pnr        
  tclsh main.tcl sta_post   
  tclsh main.tcl clean      


OUTPUTS
- Logs/<stage>.log                 
- Reports/flow_summary.txt     
- Reports/Simulation/              
- Reports/MATLAB_Bonus/            
- Reports/Synthesis/               
- Reports/PreLayout_STA/           
- Reports/GateLevelSimulation/       
- Reports/PlaceAndRoute/              
- Reports/PostLayout_STA/             

