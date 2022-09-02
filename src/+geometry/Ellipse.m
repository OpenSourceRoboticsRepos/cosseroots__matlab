classdef Ellipse < geometry.Geometry ...
    & geometry.PlanarGeometry
  %% ELLIPSE
  %
  % ELLIPSE(RADIUS)
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    MajorRadius (1, 1) double
    
    MinorRadius (1, 1) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    Radius (1, 2) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Ellipse(major, minor)
      %% ELLIPSE
      
      
      
      obj@geometry.Geometry();
      obj@geometry.PlanarGeometry();
      
      set( ...
          obj ...
        , 'Radius', [ major , minor ] ...
      );
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = geometry.Ellipse(1.0, 1.0);
      
    end
    
    
    function obj = circle(r)
      %% CIRCLE
      
      
      
      obj = geometry.Ellipse(r, r);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.MajorRadius(obj)
      %% GET.MAJORRADIUS
      
      
      
      v = obj.Radius(1);
      
    end
    
    
    function v = get.MinorRadius(obj)
      %% GET.MINORRADIUS
      
      
      
      v = obj.Radius(2);
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function a = areaImpl(obj)
      %% AREAIMPL
      
      
      
      a = pi * prod(obj.Radius);
      
    end
    
    
    function [x, y] = perimeterImpl(obj, n)
      %% PERIMETERIMPL
      
      
      
      narginchk(1, 2);
      nargoutchk(2, 2);
      
      % PERIMETER(OBJ)
      if nargin < 2 || isempty(n)
        n = 23;
      end
      
      % Linear space of angle
      t  = reshape(linspace(0, 2 * pi, n), [], 1);
      ct = cos(t);
      st = sin(t);
      
      % Get major and minor axis
      r  = obj.Radius;
      r1 = r(1);
      r2 = r(2);
      
      % Perimeter of inner and outer ring
      x = r1 * ct;
      y = r2 * st;
      
    end
    
    
    function p = planarmomentofareaImpl(obj)
      %% PLANARMOMENTOFAREAIMPL
      
      
      
      r  = obj.Radius;
      r1 = r(1);
      r2 = r(2);
      
      p = pi / 4 * r1 * r2 * diag([r2 * r2 , r1 * r1]);
      
    end
    
    
    function p = polarmomentofareaImpl(obj)
      %% POLARMOMENTOFAREAIMPL
      
      
      
      r  = obj.Radius;
      r1 = r(1);
      r2 = r(2);
      
      p = pi / 2 * r1 * r2 * ( r1 * r1 + r2 * r2 );
      
    end
    
  end
  
end
