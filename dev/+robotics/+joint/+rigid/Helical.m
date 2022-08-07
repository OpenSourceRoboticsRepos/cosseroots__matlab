classdef Helical < robotics.joint.rigid.RigidJoint
  %% HELICAL
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    Pitch (1, 1) double = 1.0;
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Helical(varargin)
      %% HELICAL
      
      
      
      % Parse arguments
      [args, pargs, nargs] = robotics.joint.rigid.Helical.parse( ...
          robotics.joint.rigid.Helical.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      pargs.NQ = 1;
      pargs.Q0 = cosseroots.state.joint(zeros(1, 1));
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.RigidJoint(pargs);
      
      % Set object properties
      obj.Pitch = args.Pitch;
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      addParameter(ip, 'Pitch', 1.0);
      
      ip.FunctionName    = 'robotics.joint.rigid.Helical';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
