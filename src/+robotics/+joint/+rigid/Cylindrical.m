classdef Cylindrical < robotics.joint.rigid.RigidJoint
  %% CYLINDRICAL
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Axis of deformation
    Axis (3, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cylindrical(varargin)
      %% CYLINDRICAL
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'NQ'    , 1 + 1 ...
        , 'NQdot' , 1 + 1 ...
        , 'NQddot', 1 + 1 ...
        , 'Q0'    , robotics.state.joint(zeros(2, 1), zeros(2, 1), zeros(2, 1)) ...
        , 'VisualShape', visualization.shape.joint.Cylindrical() ...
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
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, q)
      %% TFORMIMPL
      
      
      
      g = tform(rotm2quat(rotv2rotm(cat(1, q(1,:), repmat(obj.Axis, [ 1 , size(q, 2) ])))), obj.Axis .* q(2,:));
      
    end
    
  end
  
end
