classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) RigidJoint < robotics.joint.Joint
  %% RIGIDJOINT
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Joint space matrix
    S (6,:)
    
    % Time-derivative of joint-space matrix
    Sdot (6,:)
    
    % Force space matrix
    T (6,:)
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RigidJoint(varargin)
      %% RIGIDJOINT
      
      
      
      % Construct object
      obj@robotics.joint.Joint();
      
      % Set defaults
      set( ...
          obj ...
        , 'S'   , zeros(6, 0) ...
        , 'Sdot', zeros(6, 0) ....
        , 'T'   , eye(6, 6) ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Sealed )
    
    function g = tform(obj, q)
      %% TFORM
      
      
      
      % Backwards compatability
      if isstruct(q)
        q = q.q;
      end
      
      % Call specific joint implementation to obtain its transformation matrix
      g = tformImpl(obj, q);
      
    end
    
  end
  
  
  
  %% ABSTRACT METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, ~)
      %% TFORMIMPL
      
      
      
      g = tformunit();
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
%     function hc = canvasImpl(obj, ax, varargin)
%       %% CANVASIMPL
%       
%       
%       
%       
%     end
    
    
%     function hp = drawImpl(obj, ax, g, j, varargin)
%       %% DRAWIMPL
%       
%       
%       
%       hp = hggroup('Tag', obj.Code);
%       hpg = [ ...
%           hggroup('Tag', 'Left') ...
%         , hggroup('Tag', 'Deformation') ...
%         , hggroup('Tag', 'Right') ...
%       ];
%       set(hpg, 'Parent', hp);
%       
%       % Directors of left and right side
%       for id = 1:3
%         % Left-side director
%         hp_ = quiver3( ...
%             ax ...
%           , NaN, NaN, NaN ...
%           , NaN, NaN, NaN ...
%           , 'Tag', sprintf('D%d', id) ...
%           , 'Color', evec(id) ...
%           , 'LineStyle', '--' ...
%           , 'AutoScale', 'off' ...
%         );
%         set(hp_, 'Parent', hpg(1));
%         
%         % Right-side director
%         hp_ = quiver3( ...
%             ax ...
%           , NaN, NaN, NaN ...
%           , NaN, NaN, NaN ...
%           , 'Tag', sprintf('D%d', id) ...
%           , 'Color', evec(id) ...
%           , 'LineStyle', '-' ...
%           , 'AutoScale', 'off' ...
%         );
%         set(hp_, 'Parent', hpg(3));
%         
%       end
%       
%       % Deformation
%       hp_ = plot3( ...
%           ax ...
%         , NaN(1,2), NaN(1,2), NaN(1,2) ...
%         , 'LineStyle', '-' ...
%         , 'Color', [ 0.00 , 0.00 , 0.00 ] ...
%       );
%       set(hp_, 'Parent', hpg(2));
%       
%       % After setting up the plot objects, fill them with some data
%       redraw(obj, hp, g, j, varargin{:});
%       
%     end
%     
%     
%     function redrawImpl(obj, hp, g, j, varargin)
%       %% REDRAWIMPL
%       
%       
%       
%       % Convert transformations into local coordinates
%       [Rl, pl] = tform2cart(g);
%       [Rr, pr] = tform2cart(tformmult(g, tform(obj, j)));
%       
%       % Deformation positions
%       pd = [ pl , pr ];
%       
%       % Find all child objects for the three parts of the joint
%       hpl = findobj(hp.Children, 'Tag', 'Left');
%       hpd = findobj(hp.Children, 'Tag', 'Deformation');
%       hpr = findobj(hp.Children, 'Tag', 'Right');
%       
%       % Directors of left and right side
%       for id = 1:3
%         set( ...
%             findobj(hpl.Children, 'Tag', sprintf('D%d', id)) ...
%           , 'XData', pl(1) ...
%           , 'YData', pl(2) ...
%           , 'ZData', pl(3) ...
%           , 'UData', Rl(1,id) ...
%           , 'VData', Rl(2,id) ...
%           , 'WData', Rl(3,id) ...
%         );
%         
%         set( ...
%             findobj(hpr.Children, 'Tag', sprintf('D%d', id)) ...
%           , 'XData', pr(1) ...
%           , 'YData', pr(2) ...
%           , 'ZData', pr(3) ...
%           , 'UData', Rr(1,id) ...
%           , 'VData', Rr(2,id) ...
%           , 'WData', Rr(3,id) ...
%         );
%         
%       end
%       
%       % Deformation
%       set( ...
%           hpd.Children ...
%         , 'XData', pd(1,:) ...
%         , 'YData', pd(2,:) ...
%         , 'ZData', pd(3,:) ...
%       );
%       
%     end
    
  end
  
end
