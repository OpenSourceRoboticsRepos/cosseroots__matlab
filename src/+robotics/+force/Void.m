classdef Void < robotics.force.Force
  %% VOID
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Void()
      %% VOID
      
      
      
      obj@robotics.force.Force();
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods ( Access = protected )
    
    function F = valueImpl(obj, bdy, t, k)
      %% VALUEIMPL
      %
      % F = VALUEIMPL(OBJ, BODY, T, K)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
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
      %   F                 6x1 array of forces on body.
      
      
      
      F = zeros(6, numel(t));
      
    end
    
    
    function vF = variationImpl(obj, bdy, t, k, vk)
      %% VARIATIONIMPL
      %
      % VF = VARIATIONIMPL(OBJ, BODY, T, K, VK)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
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
      %   VF                6xV variation of force for V variations.
      
      
      
      % Variation of the gravitational force
      vF = zeros(6, size(vk, 2), numel(t));
      
    end
    
  end
  
end
