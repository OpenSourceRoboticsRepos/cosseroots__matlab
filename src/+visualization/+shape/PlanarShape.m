classdef PlanarShape < visualization.shape.Shape
  %% PLANARSHAPE
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( Dependent )
    
    PlanarSecondMomentOfArea (2, 2) double
    
    PolarSecondMomentOfArea (1, 1) double
    
    SecondMomentOfArea (3, 3) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    PlanarSecondMomentOfArea_
    
    PolarSecondMomentOfArea_
    
    SecondMomentOfArea_
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PlanarShape()
      %% PLANARSHAPE
      
      
      
      obj@visualization.shape.Shape();
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function a = area(obj)
      %% AREA
      
      
      
      a = 0;
      
    end
    
    
    function varargout = perimeter(obj, varargin)
      %% PERIMETER
      
      
      
      % PERIMETER(OBJ)
      % PERIMETER(OBJ, ARG1, ...)
      narginchk(1, Inf);
      
      % PERIMETER(___)
      % XY = PERIMETER(___)
      % [X, Y] = PERIMETER(___)
      nargoutchk(0, 2);
      
      % By default no data
      x = zeros(0, 1);
      y = zeros(0, 1);
      
      % [X, Y] = PERIMETER(OBJ)
      if nargout > 1
        varargout = {x, y};
        
      else
        varargout = {[ x , y ]};
        
      end
      
    end
    
    
    function varargout = sweep3(obj, crv, drn, varargin)
      %% SWEEP3
      %
      % SWEEP3(CRV) sweeps the geometry object cross-section along a given path.
      %
      % SWEEP3(CRV, DRN) sweeps the geometry object's cross-section along a
      % given curve and uses the provided directors for local rotation.
      %
      % XYZ = SWEEP3(...) returns the swept curve.
      %
      % [X, Y, Z] = SWEEP3(...) returns separate arrays for X, Y, and Z
      % coordinates of the swept curve.
      %
      % Inputs:
      %
      %   CRV           3xN curve along which to sweep.
      %
      %   DRN           3x3xN array of directors used for glocal rotation of the
      %                 primtive's cross-section.
      %
      % Outputs:
      %   
      %   XYZ           NxNx3 array of XYZ coordinates of the swept curve.
      %
      %   X             NxNx1 array of X-coordinates of swept curve.
      %
      %   Y             NxNx1 array of Y-coordinates of swept curve.
      %
      %   Z             NxNx1 array of Z-coordinates of swept curve.
      
      
      
      perim    = perimeter(obj, varargin{:});
      shapexyz = permute([ perim , zeros(size(perim, 1), 1) ], [2, 1]);
      
      % Count number of shape points
      nshapes = size(shapexyz, 2);

      % Multi-dimensional math over pages ftw
      xyz = permute(repmat(permute(crv, [1, 3, 2]), [1, nshapes, 1]) + pagemult(drn, shapexyz), [2, 3, 1]);

      % SWEEP3(OBJ, ___)
      % XYZ = SWEEP3(OBJ, ___)
      if nargout < 2
        varargout{1} = xyz;
      
      % [X, Y, Z] = SWEEP3(OBJ, ___)
      else
        varargout{1} = xyz(:,:,1);
        varargout{2} = xyz(:,:,2);
        varargout{3} = xyz(:,:,3);
        
      end
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.PlanarSecondMomentOfArea(obj)
      %% AREAMOMENTOFINERTIA
      
      
      
      if isempty(obj.PlanarSecondMomentOfArea_)
        obj.PlanarSecondMomentOfArea_ = make_planar_second_moment_of_area(obj);
        
      end
      
      v = obj.PlanarSecondMomentOfArea_;
      
    end
    
    
    function v = get.PolarSecondMomentOfArea(obj)
      %% POLARMOMENTOFINERTIA
      
      
      
      if isempty(obj.PolarSecondMomentOfArea_)
        obj.PolarSecondMomentOfArea_ = make_polar_second_moment_of_area(obj);
        
      end
      
      v = obj.PolarSecondMomentOfArea_;
      
    end
    
    
    function v = get.SecondMomentOfArea(obj)
      %% SecondMomentOfArea
      
      
      
      if isempty(obj.SecondMomentOfArea_)
        obj.SecondMomentOfArea_ = make_second_moment_of_area(obj);
        
      end
      
      v = obj.SecondMomentOfArea_;
      
    end
    
  end
  
  
  
  %% GEOMETRY METHODS
  methods ( Access = protected )
    
    function ami = make_planar_second_moment_of_area(obj)
      %% MAKE_PLANAR_SECOND_MOMENT_OF_AREA
      
      
      
      ami = zeros(2, 2);
      
    end
    
    
    function pmi = make_polar_second_moment_of_area(obj)
      %% MAKE_POLAR_SECOND_MOMENT_OF_AREA
      
      
      
      pmi = 0.0;
      
    end
    
    
    function moi = make_second_moment_of_area(obj)
      %% MAKE_SECOND_MOMENT_OF_AREA
      
      
      
      moi = blkdiag(obj.PlanarSecondMomentOfArea, obj.PolarSecondMomentOfArea);
      
    end
    
  end
  
end
