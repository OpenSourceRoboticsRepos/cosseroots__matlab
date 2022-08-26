classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Prismatic < robotics.joint.rigid.RigidJoint
  %% PRISMATIC
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Prismatic(varargin)
      %% PRISMATIC
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'NQ'    , 1 + 0 ...
        , 'NQdot' , 1 + 0 ...
        , 'NQddot', 1 + 0 ...
        , 'Q0'    , robotics.state.joint(zeros(1, 1), zeros(1, 1), zeros(1, 1)) ...
      );
    
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
      
      
%       % Parse arguments
%       [args, pargs, nargs] = robotics.joint.rigid.Prismatic.parse( ...
%           robotics.joint.rigid.Prismatic.inputParser() ...
%         , varargin{:} ...
%       );
%       
%       % Set properties for parent
%       pargs.NQ = 1;
%       pargs.Q0 = robotics.state.joint(zeros(1, 1));
%       
%       % Call parent constructor with left-over arguments
%       obj@robotics.joint.rigid.RigidJoint(pargs);
      
    end
    
  end
  
end
