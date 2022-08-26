classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Fixed < robotics.joint.rigid.RigidJoint
  %% FIXED
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Fixed(varargin)
      %% FIXED
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'Code'  , 'X' ...
        , 'NQ'    , 0 + 0 ...
        , 'NQdot' , 0 + 0 ...
        , 'NQddot', 0 + 0 ...
        , 'Q0'    , robotics.state.joint(zeros(0, 1), zeros(0, 1), zeros(0, 1)) ...
      );
      
      
      
%       % Parse arguments
%       [args, pargs, nargs] = robotics.joint.rigid.Fixed.parse( ...
%           robotics.joint.rigid.Fixed.inputParser() ...
%         , varargin{:} ...
%       );
%       
%       % Set properties for parent
%       pargs.Code = 'X';
%       pargs.NQ   = 0;
%       pargs.Q0   = robotics.state.joint(zeros(0, 1));
%       
%       % Call parent constructor with left-over arguments
%       obj@robotics.joint.rigid.RigidJoint(pargs);
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function g = tform(obj, qj)
      %% TFORM
      
      
      
      g = tformunit();
      
    end
    
  end
  
end
