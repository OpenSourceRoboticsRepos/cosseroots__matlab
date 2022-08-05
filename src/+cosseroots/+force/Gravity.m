classdef Gravity < cosseroots.force.Force
  %% GRAVITY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Gravity()
      %% GRAVITY
      
      
      
      obj@cosseroots.force.Force();
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods
    
    function F = value(obj, bdy, t, x)
      %% VALUE
      
      
      
      F = bdy.Mass * permute(adg(quat2tform(tform2quat(x.g))), [2, 1, 3]) * bdy.Gravity;
      
    end
    
    
    function vF = variation(obj, bdy, t, x, vx)
      %% VARIATION
      
      
      
      % Variation of the gravitational force
      vF = pagemult(permute(ady(ang2twist(twist2ang(vx.zeta))), [2, 1, 3]), value(obj, bdy, t, x));
      
    end
    
  end
  
end
