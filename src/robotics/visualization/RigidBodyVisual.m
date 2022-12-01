classdef RigidBodyVisual < smms.internal.Base ...
    & smms.mixin.Drawable ...
    & smms.internal.Named
  %% RIGIDBODYVISUAL
  
  
  
  %% INTERNAL PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    Faces    (:, :) single = zeros(0, 3, 'single')
    
    Vertices (:, 3) single = zeros(0, 3, 'single')
    
    TForm    (4, 4) double = eye(4, 4)
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent, SetAccess = protected )
    
    NFaces (1, 1) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = {?smms.internal.InternalAccess} )
    
    DefaultStyling (1, 1) struct = struct()
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RigidBodyVisual(varargin)
      %% RIGIDBODYVISUAL
      
      
      
      obj@smms.mixin.Drawable();
      obj@smms.internal.Named();
      
      setProperties(obj, nargin, varargin{:}, 'Name');
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = cuboid(name, w, d, h, varargin)
      %% CUBOID
      
      
      
      % CUBOID(NAME)
      % CUBOID(NAME, WIDTH)
      % CUBOID(NAME, WIDTH, DEPTH)
      % CUBOID(NAME, WIDTH, DEPTH, HEIGHT)
      narginchk(1, Inf);
      
      % CUBOID(___)
      % OBJ = CUBOID(___)
      nargoutchk(0, 1);
      
      % CUBOID(NAME)
      if nargin < 2 || isempty(w)
        w = 1.0;
      end
      
      % CUBOID(NAME, WIDTH)
      if nargin < 3 || isempty(d)
        d = 1.0;
      end
      
      % CUBOID(NAME, WIDTH, DEPTH)
      if nargin < 4 || isempty(h)
        h = 1.0;
      end
      
      % Create mesh for cuboid
      [f, v] = meshgen.cuboid([w,d,h]);
      
      dfltstylng = struct( ...
          'FaceColor', [ 0.666 , 0.666 , 0.666 ] ...
        , 'EdgeColor', [ 0.333 , 0.333 , 0.333 ] ...
      );
      
      obj = RigidBodyVisual(name, 'Faces', f, 'Vertices', v, 'DefaultStyling', dfltstylng, varargin{:});
      
    end
    
    
    function obj = cylinder(name, r, h, n, varargin)
      %% CYLINDER
      
      
      
      % CYLINDER(NAME)
      % CYLINDER(NAME, RADIUS)
      % CYLINDER(NAME, RADIUS, HEIGHT)
      % CYLINDER(NAME, RADIUS, HEIGHT, NUMFACES)
      narginchk(1, Inf);
      
      % CYLINDER(___)
      % OBJ = CYLINDER(___)
      nargoutchk(0, 1);
      
      % CYLINDER(NAME)
      if nargin < 2 || isempty(r)
        r = 1.0;
      end
      
      % CYLINDER(NAME, RADIUS)
      if nargin < 3 || isempty(h)
        h = 1.0;
      end
      
      % CYLINDER(NAME, RADIUS, HEIGHT)
      if nargin < 4 || isempty(n)
        n = 13;
      end
      % Backwards compatability
      if ~isnumeric(n) && isodd(numel(varargin))
        varargin = [ {n} , varargin ];
        n = 13;
      end
      
      % Create mesh for cylinder
      [f, v] = meshgen.cylinder([r, h], n);
      
      dfltstylng = struct( ...
          'FaceColor', [ 0.666 , 0.666 , 0.666 ] ...
        , 'EdgeColor', [ 0.333 , 0.333 , 0.333 ] ...
      );
      
      obj = RigidBodyVisual(name, 'Faces', f, 'Vertices', v, 'DefaultStyling', dfltstylng, varargin{:});
      
    end
    
    
    function obj = ellipsoid(name, rx, ry, rz, varargin)
      %% ELLIPSOID
      
      
      
      % ELLIPSOID(NAME)
      % ELLIPSOID(NAME, RADIUSX)
      % ELLIPSOID(NAME, RADIUSX, RADIUSY)
      % ELLIPSOID(NAME, RADIUSX, RADIUSY, RADIUSZ)
      narginchk(1, Inf);
      
      % ELLIPSOID(___)
      % OBJ = ELLIPSOID(___)
      nargoutchk(0, 1);
      
      % ELLIPSOID(NAME)
      if nargin < 2 || isempty(rx)
        rx = 1.0;
      end
      
      % ELLIPSOID(NAME, RADIUSX)
      if nargin < 3 || isempty(ry)
        ry = 1.0;
      end
      
      % ELLIPSOID(NAME, RADIUSX, RADIUSY)
      if nargin < 4 || isempty(rz)
        rz = 1.0;
      end
      
      % Create mesh for ellipsoid
      [f, v] = meshgen.ellipsoid([rx, ry, rz]);
      
      dfltstylng = struct( ...
          'FaceColor', [ 0.666 , 0.666 , 0.666 ] ...
        , 'EdgeColor', [ 0.333 , 0.333 , 0.333 ] ...
      );
      
      obj = RigidBodyVisual(name, 'Faces', f, 'Vertices', v, 'DefaultStyling', dfltstylng, varargin{:});
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.NFaces(obj)
      %% GET.NFACES
      
      
      
      v = size(obj.Faces, 1);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.DefaultStyling(obj, v)
      %% SET.DEFAULTSTYLING
      
      
      
      obj.DefaultStyling = transpose(cat(2, fieldnames(v), struct2cell(v)));
      
    end
    
  end
  
  
  
  %% VISUALIZATION METHODS
  methods ( Sealed , Access = protected )
    
    function h = drawImpl(obj, ax, varargin)
      %% DRAWIMPL
      
      
      
      h  = hgtransform( ...
            ax ...
          , 'Tag'   , obj.Name ...
          , 'Matrix', obj.TForm ...
        );
      
      hf = patch( ...
          ax ...
        , 'Faces'   , obj.Faces ...
        , 'Vertices', obj.Vertices ...
        , 'Clipping', 'off' ...
      );
      
      set(hf, 'Parent', h);
      
    end
    
    
    function styleImpl(obj, hp, varargin)
      %% STYLEIMPL
      
      
      
      set(hp.Children(1), varargin{:});
      
    end
    
    
    function s = defaultStyleImpl(obj)
      %% DEFAULTSTYLEIMPL
      
      
      
      s = obj.DefaultStyling;
      
    end
    
  end
  
end
