classdef Void < cosseroots.force.Force
  %% VOID
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Void()
      %% VOID
      
      
      
      obj@cosseroots.force.Force();
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods
    
    function F = value(obj, bdy, t, x)
      %% VALUE
      
      
      
      F = zeros(6, 1);
      
    end
    
    
    function vF = variation(obj, bdy, t, x, vx)
      %% VARIATION
      
      
      
      % Variation of the gravitational force
      vF = zeros(6, size(vx.zeta, 2));
      
    end
    
  end
  
end
