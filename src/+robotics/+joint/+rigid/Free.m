classdef Free < robotics.joint.rigid.RigidJoint
  %% FREE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Free(varargin)
      %% FREE
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'Code'  , 'F' ...
        , 'NQ'    , 4 + 3 ...
        , 'NQdot' , 3 + 3 ...
        , 'NQddot', 3 + 3 ...
        , 'Q0'    , robotics.state.joint(tformunit(), twistzero(), twistzero()) ...
        , 'S', [ ...
            1 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 1 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 1 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 1 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 1 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 1 ; ...
          ] ...
        , 'Sdot', [ ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
          ] ...
        , 'T', zeros(6, 0) ...
      );
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, q)
      %% TFORMIMPL
      
      
      
      g = q;
      
    end
    
    
    function q = randQImpl(obj)
      %% RANDQIMPL
      
      
      
      q = tformrand();
      
    end
    
    
    function q = q0Impl(obj)
      %% Q0IMPL
      
      
      
      q = robotics.state.joint(tformzero(), twistzero(),twistzero());
      
    end
    
    
    function h = drawImpl(obj, ax, t, g, q)
      %% DRAWIMPL
      
      
      
      h = hggroup(ax, 'Tag', obj.Code);
      
    end
    
    
    function redrawImpl(obj, h, t, g, q)
      %% REDRAWIMPL
      
      
      
    end
    
  end
  
end
