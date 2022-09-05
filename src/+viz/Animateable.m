classdef Animateable < viz.Drawable
  %% ANIMATEABLE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Animateable()
      %% ANIMATEABLE
      
      
      
      obj@viz.Drawable();
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function animate(obj, t, varargin)
      %% ANIMATE
      
      
      
      % Require at least one argument
      narginchk(1, Inf);
      
      % Get an axes object
      [cax, args] = axescheck(t, varargin{:});
      
      % Prepare an axes object if none given
      if isempty(cax) || ishghandle(cax, 'axes')
        cax = newplot(cax);
        pax = cax;
      else
        pax = cax;
        cax = ancestor(cax, 'Axes');
      end
      
      % Validate inputs
      [rargs, kvargs] = validateInputs(obj, args{:});
      
      % Add to current axes
      if ~ishold(cax)
        coHold = onCleanup(@() hold(cax, 'off'));
      end
      hold(cax, 'on');
      
      % Draw the graphics object
      hh = drawImpl(obj, pax, rargs{:});
      
      % Set parent of graphics object to be the axes object
      set(hh, 'Parent', pax);
      
      % Style the graphics object
      sargs = defaultstyle(obj);
      style(obj, hh, sargs{:}, kvargs{:});
      
      % Initialize loop variables
      isdone = false;
      it = 1;
      
      % Loop for animation
      while ~isdone
        % Redraw everything
        redraw(obj, h, args{:});
        
        % Advance counter
        it = it + 1;
        % And check if we are done animating
        isdone = it > nt;
        
      end
      
    end
    
  end
  
  
  
  methods ( Abstract )
    
    h = draw(obj, ax, varargin)
      %% DRAW
    
    redraw(o, h, varargin)
      %% REDRAW
    
  end
  
end
