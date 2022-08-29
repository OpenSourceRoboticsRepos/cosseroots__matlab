classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Revolute < robotics.joint.rigid.RigidJoint
  %% REVOLUTE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Revolute(varargin)
      %% REVOLUTECYLINDRICAL
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'NQ'    , 0 + 1 ...
        , 'NQdot' , 0 + 1 ...
        , 'NQddot', 0 + 1 ...
        , 'Q0'    , robotics.state.joint(zeros(1, 1), zeros(1, 1), zeros(1, 1)) ...
      );
    
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
end
