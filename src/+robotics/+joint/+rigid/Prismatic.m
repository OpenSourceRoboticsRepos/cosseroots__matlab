classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Prismatic < robotics.joint.rigid.RigidJoint
  %% PRISMATIC
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Axis of deformation
    Axis (3, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Prismatic(varargin)
      %% PRISMATIC
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'NQ'    , 1 + 0 ...
        , 'NQdot' , 1 + 0 ...
        , 'NQddot', 1 + 0 ...
        , 'Q0'    , robotics.state.joint(zeros(1, 1), zeros(1, 1), zeros(1, 1)) ...
        , 'VisualShape', visualization.shape.joint.Prismatic() ...
      );
      
      % Set defaults
      set( ...
          obj ...
        , 'Axis', delta(1, 3) ...
      );
    
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, q)
      %% TFORMIMPL
      
      
      
      g = trans2tform(obj.Axis .* q(1,:));
      
    end
    
  end
  
end
