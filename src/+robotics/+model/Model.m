%#ok<*MCSUP>
classdef Model < handle ...
    & matlab.mixin.SetGet ...
    & viz.mixin.Animatable
  %% MODEL
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Absolute vector of gravity of normalized direction and gravity constant
    Gravity (6, 1) double
    
    % World object defining i.a., world transformation
    World (1, 1)
    
    % Body controllers
    BodyController (1, :) cell
    
    % System controller
    Controller (1, :)
    
    % Additional user data
    UserData (1, 1) struct
    
  end
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Spatial vector of direction of gravity
    GravityDirection (6, 1) double
    
    % Constant of gravity
    GravityConstant (1, 1) double
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Body objects
    Body (1, :) cell
    
    % Joint objects
    Joint (1, :) cell
    
    % Kinematic tree
    Tree (1, :) struct
    
    % Whether model is floating base or not
    FloatingBase (1, 1) logical
    FixedBase (1, 1) logical
    
    % Index of structs
    Index (1, :) struct
    
    % Number of bodies
    NBodies (1, 1) double
    
    % Number of joints
    NJoints (1, 1) double
    
    % Number of joint DOF
    NQ     (1, 1) double
    NQdot  (1, 1) double
    NQddot (1, 1) double
    
    % Number of variations
    NV (1, 1) double
    
  end
  
  
  
  %% READ-ONLY COUNTERS
  properties ( Dependent )
    
    % Number of body controllers
    NBodyControllers (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Model(varargin)
      %% MODEL
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      % Construct object
      obj@handle();
      obj@matlab.mixin.SetGet();
      obj@viz.mixin.Animatable();
      
      % Set defaults
      set( ...
          obj ...
        , 'Body'            , {} ...
        , 'BodyController'  , {} ...
        , 'Gravity'         , 0.00 * [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ] ...
        , 'Joint'           , {} ...
        , 'UserData'        , struct() ...
        , 'World'           , robotics.body.World() ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
      % Counter of bodies and joints
      obj.NBodies = numel(obj.Body);
      obj.NJoints = numel(obj.Joint);
      
      % Count things
      obj.NQ     = sum(cellfun(@(j) j.NQ    , obj.Joint));
      obj.NQdot  = sum(cellfun(@(j) j.NQdot , obj.Joint));
      obj.NQddot = sum(cellfun(@(j) j.NQddot, obj.Joint));
      obj.NV = obj.NQddot;
      
      % Create indices of where the joint's statesare inside the state vecotr
      obj.Index = repmat(struct('Q', [], 'Qdot', [], 'Qddot', [], 'VQ', [], 'VQdot', [], 'VQddot', []), 1, obj.NJoints);
      off = [ 0 , obj.NQ , obj.NQ + obj.NQdot , 0 * obj.NV , 1 * obj.NV , 2 * obj.NV ];
      % Loop over all joints: we will stack the states as [ Q , QDOT , QDDOT ]
      % for all joints
      for ij = 1:obj.NJoints
        % Get joint
        j_ = obj.Joint{ij};
        
        % Set its indices
        obj.Index(ij).Q      = off(1) + (1:j_.NQ);
        obj.Index(ij).Qdot   = off(2) + (1:j_.NQdot);
        obj.Index(ij).Qddot  = off(3) + (1:j_.NQddot);
        obj.Index(ij).VQ     = off(4) + (1:j_.NQddot);
        obj.Index(ij).VQdot  = off(5) + (1:j_.NQddot);
        obj.Index(ij).VQddot = off(6) + (1:j_.NQddot);
        
        % And advance the offsets
        off = off + [ j_.NQ , j_.NQdot , j_.NQddot , j_.NQddot , j_.NQddot , j_.NQddot ];
        
      end
      
      % Ensure world has right sized of variations
      obj.World.vG0 = zeros(7, obj.NV);
      
      % Set floating base property based on type of first joint
      if obj.NJoints && isequal(char(obj.Joint{1}.Code), 'F')
        obj.FloatingBase = true;
        
      end
      % Negate the property of being a floating base to get info about it being
      % a fixed base
      obj.FixedBase = ~obj.FloatingBase;
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.NBodyControllers(obj)
      %% GET.NBODYCONTROLLERS
      
      
      
      v = numel(obj.BodyController);
      
    end
    
    
    function v = get.GravityDirection(obj)
      %% GET.GRAVITYDIRECTION
      
      
      
      gc = obj.GravityConstant;
      
      if ~isclose(gc, 0)
        v = obj.Gravity ./ gc;
        
      else
        v = zeros(6, 1);
        
      end
      
    end
    
    
    function v = get.GravityConstant(obj)
      %% GET.GRAVITYCONSTANT
      
      
      
      v = norm(obj.Gravity);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.GravityDirection(obj, gd)
      %% SET.GRAVITYDIRECTION
      
      
      
      % Ensure gravity direction is normalized
      obj.Gravity = obj.GravityConstant .* ( gd ./ norm(gd) );
      
    end
    
    
    function set.GravityConstant(obj, gc)
      %% SET.GRAVITYCONSTANT
      
      
      
      % Ensure gravity points in the original direction but with a different
      % scale
      obj.Gravity = gc .* obj.GravityDirection;
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function c = initialState(obj)
      %% INITIALSTATE
      
      
      
      % Number of joints
      nj = obj.NJoints;
      
      % Initialize state cells
      q_     = cell(1, nj);
      qdot_  = cell(1, nj);
      qddot_ = cell(1, nj);
      
      % Loop over each joint
      for ij = 1:nj
        % Get the joint's initial state
        qr_ = initialState(obj.Joint{ij});
        
        % And push data in
        q_{ij}     = state2pos(qr_);
        qdot_{ij}  = state2vel(qr_);
        qddot_{ij} = state2acc(qr_);
        
      end
      
      % Build joint state vector
      c = KinematicState( ...
          cat(1, q_{:}) ...
        , cat(1, qdot_{:}) ...
        , cat(1, qddot_{:}) ...
      );
      
    end
    
    
    function c = randomState(obj)
      %% RANDOMSTATE
      
      
      
      % Number of joints
      nj = obj.NJoints;
      
      % Initialize state cells
      q_     = cell(1, nj);
      qdot_  = cell(1, nj);
      qddot_ = cell(1, nj);
      
      % Loop over each joint
      for ij = 1:nj
        % Get the joint's initial state
        qr_ = randomState(obj.Joint{ij});
        
        % And push data in
        q_{ij}     = state2pos(qr_);
        qdot_{ij}  = state2vel(qr_);
        qddot_{ij} = state2acc(qr_);
        
      end
      
      % Build joint state vector
      q = JointState( ...
          cat(1, q_{:}) ...
        , cat(1, qdot_{:}) ...
        , cat(1, qddot_{:}) ...
      );
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function n = narginImpl(obj)
      %% NARGINIMPL
      
      
      
      % DRAW(OBJ, T, Q)
      n = 2;
      
    end
    
    
    function h = drawImpl(obj, ax, t, q)
      %% DRAWIMPL
      
      
      
      % Ensure axes is marked as initialized when drawing a model
      if ~isfield(ax.UserData, 'Initialized') || ~ax.UserData.Initialized
        ax.DataAspectRatio    = [ 1 , 1 , 1 ];
        ax.PlotBoxAspectRatio = [ 1 , 1 , 1 ];
        ax.UserData.Initialized = true;
      end
      
      % Group for the whole model
      h = hgtransform(ax, 'Tag', 'Model');
      
      % Group for all bodies and all joints
      hb = hggroup(ax, 'Parent', h, 'Tag', 'Body');
      hj = hggroup(ax, 'Parent', h, 'Tag', 'Joint');
      
      % Number of joints
      nj = obj.NJoints;
      
      % World configuration
      gw = obj.World.G0;
      kw = RigidBodyState(gw);
      % Set world transformation
      set(h, 'Matrix', tform2tmat(gw));
      
      % Ensure model state is a joint state object
      qj_ = JointState.cast(q, 'split', [ obj.NQ , obj.NQdot , obj.NQddot ]);
      
      % Reconstruct states of each joint
      [kk, ~, kb] = robotics.kinematics.forward(obj, t, qj_);
      k  = num2cell(kk, 1);
      
      % Cell array per joint state
      qj_ = raw(qj_);
      qj_ = arrayfun(@(ind) qj_([ ind.Q , ind.Qdot , ind.Qddot ]), obj.Index, 'UniformOutput', false);
      
      % Loop over each body and plot it
      for ij = 1:nj
        % Body object, its parent index, and the joint object
        jnt_   = obj.Joint{ij};
        brnch_ = obj.Tree(ij);
        prnt_  = brnch_.Parent;
        bdy_   = obj.Body{ij};
        q_     = qj_{ij};
        
        % Parent is world
        if prnt_ == 0
          kp_ = kw;
          
        % Parent is another body
        else
          kp_ = k{prnt_};
          
        end
        
        %%% First, handle the joint
        % Draw joint
        hj_ = draw( ...
            jnt_ ...
          , ax ...
          , t ...
          , tformmult(state2pos(kp_), brnch_.GTree) ...
          , q_ ...
        );
        % Push joint graphics object into the list of all joints
        set(hj_, 'Parent', hj, 'Tag', sprintf('Joint%d', ij));
      
        %%% Second, handle the body
        % Draw body
        hb_ = draw( ...
            bdy_ ...
          , ax ...
          , t ...
          , tformmult(state2pos(k{ij}), brnch_.GBody) ...
        );
        % And assign body to its local transformation relative to the joint
        set(hb_, 'Parent', hb, 'Tag', sprintf('Body%d', ij));
        
      end
      
      % Adjust axes limits according to data
      adjust_limits(obj, ax, tform2trans(state2pos(kb)));
      
    end
    
    
    function redrawImpl(obj, h, t, q)
      %% REDRAWIMPL
      
      
      
      % Group for all bodies and all joints
      hb = findobj(h, 'Tag', 'Body');
      hj = findobj(h, 'Tag', 'Joint');
      
      % Number of joints
      nj = obj.NJoints;
      
      % World configuration
      gw = obj.World.G0;
      kw = RigidBodyState(gw);
      
      % Ensure model state is a joint state object
      qj_ = JointState.cast(q, 'split', [ obj.NQ , obj.NQdot , obj.NQddot ]);
      
      % Reconstruct states of each joint
      [kk, ~, kb] = robotics.kinematics.forward(obj, t, qj_);
      k  = num2cell(kk, 1);
      
      % Cell array per joint state
      qj_ = raw(qj_);
      qj_ = arrayfun(@(ind) qj_([ ind.Q , ind.Qdot , ind.Qddot ]), obj.Index, 'UniformOutput', false);
      
      % Loop over each body and plot it
      for ij = 1:nj
        % Body object, its parent index, and the joint object
        jnt_   = obj.Joint{ij};
        brnch_ = obj.Tree(ij);
        prnt_  = brnch_.Parent;
        bdy_   = obj.Body{ij};
        ind_   = obj.Index(ij);
        q_     = qj_{ij};
        
        % Parent is world
        if prnt_ == 0
          kp_ = kw;
          
        % Parent is another body
        else
          kp_ = k{prnt_};
          
        end
        
        %%% First, handle the joint
        % Draw joint
        redraw( ...
            jnt_ ...
          , findobj(hj, 'Tag', sprintf('Joint%d', ij)) ...
          , t ...
          , tformmult(state2pos(kp_), brnch_.GTree) ...
          , q_ ...
        );
      
        %%% Second, handle the body
        % Draw body
        redraw( ...
            bdy_ ...
          , findobj(hb, 'Tag', sprintf('Body%d', ij)) ...
          , t ...
          , tformmult(state2pos(k{ij}), brnch_.GBody) ...
        );
        
      end
      
      % Adjust axes limits according to data
      adjust_limits(obj, ancestor(h, 'axes'), tform2trans(state2pos(kb)));
      
    end
    
    
    function adjust_limits(obj, ax, data)
      %% ADJUST_LIMITS
      
      
      
      % Minimum, maximum of data, and their mid-point
      mind = min(data, [], 2);
      maxd = max(data, [], 2);
      midd = ( maxd + mind ) ./ 2;
      
      % Data range
      dr = maxd - mind;
      % New data limits with 7% margin
      axl = midd + 1.10 * [ -dr , +dr ] / 2;
      
      % Get all axes extrema
      xl = [ ax.XAxis.Limits , axl(1,:) ];
      yl = [ ax.YAxis.Limits , axl(2,:) ];
      zl = [ ax.ZAxis.Limits , axl(3,:) ];
      
      % And update axes limits to new minumum and maximum levels
      ax.XAxis.Limits = minmax(xl);
      ax.YAxis.Limits = minmax(yl);
      ax.ZAxis.Limits = minmax(zl);
      
    end
    
    
    function styleImpl(obj, h, varargin)
      %% STYLEIMPL
      
      
      
      % Group for all bodies and all joints
      hb = findobj(h, 'Tag', 'Body');
      hj = findobj(h, 'Tag', 'Joint');
      
      % Number of joints
      nj = obj.NJoints;
      
      % Loop over each joint and body and style them
      for ij = 1:nj
        % Style joint
        style(obj.Joint{ij}, findobj(hj, 'Tag', sprintf('Joint%d', ij)));
        
        % Style body
        style(obj.Body{ij}, findobj(hb, 'Tag', sprintf('Body%d', ij)));
        
      end
      
    end
    
    
    function [tout, qout] = prepareArgumentsImpl(obj, tin, qin)
      %% PREPAREARGUMENTSIMPL
      
      
      
      % Loop over every argument and turn it into a cell array splitting it
      % along its last dimension
      nt = numel(tin);
      tout = num2cell(tin, 1);
      qout = cell(1, nt);
      
      for it = 1:nt
        qout{it} = JointState.cast(qin.RawData(:,it), 'split', [ obj.NQ , obj.NQdot , obj.NQddot ]);
        
      end
      
    end
    
  end
  
end
