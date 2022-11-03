classdef EmptyEnvironment < Environment
  %% EMPTYENVIRONMENT
  
  
  
  %% FINAL IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function Fext = externalForcesImpl(obj, q, ~)
      %% EXTERNALFORCESIMPL
      
      
      Fext = zeros(6, obj.Simulator.Tree.NumBody, size(q, 2));
      
    end
    
  end
  
end
