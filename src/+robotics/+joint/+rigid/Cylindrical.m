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
      
      
%       % Parse arguments
%       [args, pargs, nargs] = robotics.joint.rigid.Cylindrical.parse( ...
%           robotics.joint.rigid.Cylindrical.inputParser() ...
%         , varargin{:} ...
%       );
%       
%       % Set properties for parent
%       pargs.NQ = 2;
%       pargs.Q0 = robotics.state.joint(zeros(2, 1));
%       
%       % Call parent constructor with left-over arguments
%       obj@robotics.joint.rigid.RigidJoint(pargs);
      
    end
    
  end
  
end
