classdef ExecTime < matlab.System
  %% EXECTIME
  
  
  
  %% PUBLIC NONTUNABLE PROPERTIES
  properties ( Nontunable )
    
    ExecutionTime (1, 1) double = 5 * 1e-3
    
  end
  
  
  
  %% FINAL METHODS
  methods ( Sealed )
    
    function tf = executes(obj, t)
      %% EXECUTES
      
      
      tf = isclose(round(rem(t, obj.ExecutionTime) * 1e3, 2), 0);
      
    end
    
  end
  
end
