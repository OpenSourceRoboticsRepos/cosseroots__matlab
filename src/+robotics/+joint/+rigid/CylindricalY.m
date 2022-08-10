classdef CylindricalY < robotics.joint.rigid.Cylindrical
  %% CYLINDRICALY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = CylindricalY(varargin)
      %% CYLINDRICALY
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.rigid.CylindricalY.parse( ...
          robotics.joint.rigid.CylindricalY.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Cy';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.Cylindrical(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.CylindricalY';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
