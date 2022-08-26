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
      
      
      
%       % Parse arguments
%       [args, pargs, nargs] = robotics.joint.rigid.Revolute.parse( ...
%           robotics.joint.rigid.Revolute.inputParser() ...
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
