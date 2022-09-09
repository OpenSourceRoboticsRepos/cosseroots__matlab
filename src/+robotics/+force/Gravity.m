classdef Gravity < robotics.force.Force
  %% GRAVITY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Gravity(varargin)
      %% GRAVITY
      
      
      
      % Construct object
      obj@robotics.force.Force();
      
      % Set user-defined properties
      if nargin > 0 
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods ( Access = protected )
    
    function F = valueImpl(obj, ~, t, k)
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
      
      
      
      bdy = obj.Parent;
      
      F = pagemult( ...
          permute( ...
              adg( ...
                quat2tform(tform2quat(k2tform(k))) ...
              ) ...
            , [ 2 , 1 , 3 ] ...
          ) ...
        , bdy.SpatialInertiaMatrix * bdy.Gravity ...
      );
      
    end
    
    
    function vF = variationImpl(obj, ~, t, k, vk)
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
      vF = -adaty(value(obj, [], t, k)) * ang2twist(twist2ang(vk2zeta(vk)));
      
    end
    
  end
  
end
