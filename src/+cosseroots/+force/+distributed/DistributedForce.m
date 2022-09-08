classdef DistributedForce < robotics.force.Force
  %% DISTRIBUTEDFORCE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = DistributedForce()
      %% DISTRIBUTEDFORCE
      
      
      
      obj@robotics.force.Force();
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods
    
    function F = value(obj, bdy, s, t, k)
      %% VALUE
      %
      % F = VALUE(OBJ, BODY, S, T, K)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      % 
      %   S                 1xN array of path coordinates.
      %
      %   T                 Scalar time.
      %
      %   K                 Kinematic state with fields
      %                       g       7x1
      %                       eta     6x1
      %                       etadot  6x1
      %
      % Outputs:
      %
      %   F                 6xN array of forces along path.
      
      
      
      F = zeros(6, numel(s));
      
    end
    
    
    function vF = variation(obj, bdy, s, t, k, vk)
      %% VARIATION
      %
      % VF = VARIATION(OBJ, BODY, S, T, K, VK)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      % 
      %   S                 1xN array of path coordinates.
      %
      %   T                 Scalar time.
      %
      %   K                 Kinematic state with fields
      %                       g       7x1
      %                       eta     6x1
      %                       etadot  6x1
      %
      %   VK                State of kinematic variation with fields
      %                       zeta    6xV
      %                       eta     6xV
      %                       etadot  6xV
      %
      % Outputs:
      %
      %   VF                6xVxN variation of force for V variations along
      %                     path.
      
      
      
      vF = zeros(6, size(vk, 2));
      
    end
    
  end
  
end
