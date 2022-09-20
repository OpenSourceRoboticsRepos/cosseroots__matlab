classdef Fixed < robotics.joint.rigid.RigidJoint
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
      );
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, c)
      %% TFORMIMPL
      
      
      
      g = tformzero();
      
    end
    
    
    function h = drawImpl(obj, ax, t, g, c)
      %% DRAWIMPL
      
      
      
      h = hggroup(ax, 'Tag', obj.Code);
      
    end
    
    
    function redrawImpl(obj, h, t, g, c)
      %% REDRAWIMPL
      
      
      
    end
    
  end
  
end
