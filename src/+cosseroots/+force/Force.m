classdef Force < handle
  %% FORCE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Force()
      %% FORCE
      
      
      
      obj@handle();
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods
    
    function F = value(obj, bdy, t, x)
      %% VALUE
      %
      % VALUE(FORCE, BODY, T, X)
      
      
      
      F = zeros(6, 1);
      
    end
    
    
    function vF = variation(obj, bdy, t, x, vx)
      %% VARIATION
      %
      % VARIATION(FORCE, BODY, T, X, VX)
      
      
      
      vF = zeros(6, size(vx.zeta, 2));
      
    end
    
  end
  
end
