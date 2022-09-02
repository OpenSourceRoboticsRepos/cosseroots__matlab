classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Revolute < robotics.joint.rigid.RigidJoint
  %% REVOLUTE
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Axis of deformation
    Axis (3, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Revolute(varargin)
      %% REVOLUTECYLINDRICAL
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'NQ'    , 0 + 1 ...
        , 'NQdot' , 0 + 1 ...
        , 'NQddot', 0 + 1 ...
        , 'Q0'    , robotics.state.joint(zeros(1, 1), zeros(1, 1), zeros(1, 1)) ...
        , 'VisualShape', visualization.shape.joint.Revolute() ...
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
      
      
      
      g = rotm2tform(rotv2rotm(cat(1, q(1,:), repmat(obj.Axis, [ 1 , size(q, 2) ]))));
      
    end
    
  end
  
end
