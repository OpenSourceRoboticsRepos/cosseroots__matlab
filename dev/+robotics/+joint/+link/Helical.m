classdef Helical < robotics.joint.link.Joint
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
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.Helical.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.NQ = 1;
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Joint(vargs);
      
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
      
      ip.FunctionName    = 'robotics.joint.link.Helical';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
