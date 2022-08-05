classdef CylindricalZ < robotics.joint.link.Cylindrical
  %% REVOLUTEZ
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = CylindricalZ(varargin)
      %% REVOLUTEZ
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.CylindricalZ.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Cz';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Cylindrical(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.CylindricalZ';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
