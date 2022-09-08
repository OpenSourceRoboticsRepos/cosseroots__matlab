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
  methods ( Access = protected )
    
    function F = valueImpl(obj, bdy, s, t, k)
      %% VALUEIMPL
      %
      % F = VALUEIMPL(OBJ, BODY, S, T, K)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      % 
      %   S                 1xS array of path coordinates.
      %
      %   T                 1xT array of time values.
      %
      %   K                 Kinematic state with fields
      %                       g       7xT
      %                       eta     6xT
      %                       etadot  6xT
      %
      % Outputs:
      %
      %   F                 6xSxT array of forces along path.
      
      
      
      F = zeros(6, numel(s), numel(t));
      
    end
    
    
    function vF = variationImpl(obj, bdy, s, t, k, vk)
      %% VARIATIONIMPL
      %
      % VF = VARIATIONIMPL(OBJ, BODY, S, T, K, VK)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      % 
      %   S                 1xS array of path coordinates.
      %
      %   T                 1xT array of times values.
      %
      %   K                 Kinematic state with fields
      %                       g       7xT
      %                       eta     6xT
      %                       etadot  6xT
      %
      %   VK                State of kinematic variation with fields
      %                       zeta    6xVxT
      %                       eta     6xVxT
      %                       etadot  6xVxT
      %
      % Outputs:
      %
      %   VF                6xVxSxT variation of force for V variations along
      %                     path.
      
      
      
      vF = zeros(6, size(vk, 2), numel(s), numel(t));
      
    end
    
  end
  
end
