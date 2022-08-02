classdef CylindricalZ < robotics.joint.Cylindrical
  %% REVOLUTEZ
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = CylindricalZ(varargin)
      %% REVOLUTEZ
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.Joint.parse( ...
          robotics.joint.CylindricalZ.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Cz';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.Cylindrical(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.CylindricalZ';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
