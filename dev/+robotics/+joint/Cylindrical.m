classdef Cylindrical < robotics.joint.Joint
  %% CYLINDRICAL
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cylindrical(varargin)
      %% CYLINDRICAL
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.Joint.parse( ...
          robotics.joint.Cylindrical.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.NQ = 2;
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.Joint(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.Cylindrical';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
