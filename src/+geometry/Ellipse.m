classdef Ellipse < geometry.Geometry ...
    & geometry.Planar
  %% ELLIPSE
  %
  % ELLIPSE()
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent )
    
    MajorRadius (1, 1) double
    
    MinorRadius (1, 1) double
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( PartialMatchPriority = 10 , Dependent )
    
    MajorDiameter (1, 1) double
    
    MinorDiameter (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Ellipse(varargin)
      %% ELLIPSE
      
      
      
      % Construct object
      obj@geometry.Geometry();
      obj@geometry.Planar();
      
      % Set defaults
      set( ...
          obj ...
        , 'Dimensions', ones(1, 2) ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set( ...
            obj ...
          , varargin{:} ...
        );
        
      end
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.MajorRadius(obj)
      %% GET.MAJORRADIUS
      
      
      
      v = obj.Dimensions(1);
      
    end
    
    
    function v = get.MinorRadius(obj)
      %% GET.MINORRADIUS
      
      
      
      v = obj.Dimensions(2);
      
    end
    
    
    function v = get.MajorDiameter(obj)
      %% GET.MAJORDIAMETER
      
      
      
      v = 2 * obj.MajorRadius;
      
    end
    
    
    function v = get.MinorDiameter(obj)
      %% GET.MINORDIAMETER
      
      
      
      v = 2 * obj.MinorRadius;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.MajorRadius(obj, v)
      %% SET.MAJORRADIUS
      
      
      
      obj.Dimensions(1) = v;
      
    end
    
    
    function set.MinorRadius(obj, v)
      %% SET.MINORRADIUS
      
      
      
      obj.Dimensions(2) = v;
      
    end
    
    
    function set.MajorDiameter(obj, v)
      %% SET.MINORDIAMETER
      
      
      
      obj.MajorRadius = v / 2;
      
    end
    
    
    function set.MinorDiameter(obj, v)
      %% SET.MINORRADIUS
      
      
      
      obj.MinorRadius = v / 2;
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function a = areaImpl(obj)
      %% AREAIMPL
      
      
      
      a = pi * prod(obj.Dimensions);
      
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
      
      % Get all dimensions
      dims  = obj.Dimensions;
      
      % And split
      r1 = dims(1);
      r2 = dims(2);
      
      % Perimeter of inner and outer ring
      x = r1 * ct;
      y = r2 * st;
      
    end
    
    
    function p = planarmomentofareaImpl(obj)
      %% PLANARMOMENTOFAREAIMPL
      
      
      
      % Get all dimensions
      dims  = obj.Dimensions;
      
      % And split
      r1 = dims(1);
      r2 = dims(2);
      
      p = pi / 4 * r1 * r2 * diag([r2 * r2 , r1 * r1]);
      
    end
    
    
    function p = polarmomentofareaImpl(obj)
      %% POLARMOMENTOFAREAIMPL
      
      
      
      % Get all dimensions
      dims  = obj.Dimensions;
      
      % And split
      r1 = dims(1);
      r2 = dims(2);
      
      p = pi / 2 * r1 * r2 * ( r1 * r1 + r2 * r2 );
      
    end
    
  end
  
end
