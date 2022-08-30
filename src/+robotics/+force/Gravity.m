classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Gravity < robotics.force.Force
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
      
      
      
      F = pagemult(permute(adg(quat2tform(tform2quat(x.g))), [2, 1, 3]), bdy.SpatialInertiaMatrix * bdy.Gravity);
      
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
      
      
      
      % Variation of the gravitational force
      vF = -adaty(value(obj, bdy, t, x)) * ang2twist(twist2ang(vx.zeta));
      
    end
    
  end
  
end
