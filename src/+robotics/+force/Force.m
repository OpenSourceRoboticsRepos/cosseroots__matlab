classdef Force < handle ...
    & matlab.mixin.SetGet
  %% FORCE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Force()
      %% FORCE
      
      
      
      obj@handle();
      obj@matlab.mixin.SetGet();
      
    end
    
  end
  
  
  
  %% GENERAL METHODS
  methods
    
    function F = value(obj, bdy, t, x)
      %% VALUE
      %
      % F = VALUE(OBJ, BODY, T, X)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      % 
      %   T                 Scalar time.
      %
      %   X                 Kinematic state with fields
      %                       g       7x1
      %                       eta     6x1
      %                       etadot  6x1
      %
      % Outputs:
      %
      %   F                 6x1 array of forces on body.
      
      
      
      F = zeros(6, 1);
      
    end
    
    
    function vF = variation(obj, bdy, t, x, vx)
      %% VARIATION
      %
      % VF = VARIATION(OBJ, BODY, T, X, VX)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      %
      %   T                 Scalar time.
      %
      %   X                 Kinematic state with fields
      %                       g       7x1
      %                       eta     6x1
      %                       etadot  6x1
      %
      %   VX                State of kinematic variation with fields
      %                       zeta    6xV
      %                       eta     6xV
      %                       etadot  6xV
      %
      % Outputs:
      %
      %   VF                6xV variation of force for V variations.
      
      
      
      vF = zeros(6, size(vx.zeta, 2));
      
    end
    
  end
  
end
