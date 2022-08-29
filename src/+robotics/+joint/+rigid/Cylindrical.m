classdef Cylindrical < robotics.joint.rigid.RigidJoint
  %% CYLINDRICAL
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cylindrical(varargin)
      %% CYLINDRICAL
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'NQ'    , 1 + 1 ...
        , 'NQdot' , 1 + 1 ...
        , 'NQddot', 1 + 1 ...
        , 'Q0'    , robotics.state.joint(zeros(2, 1), zeros(2, 1), zeros(2, 1)) ...
      );
    
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
end
