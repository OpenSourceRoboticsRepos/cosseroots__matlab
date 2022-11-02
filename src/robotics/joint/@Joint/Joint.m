classdef ( Abstract , Hidden ) Joint < smms.internal.Base ...
    & smms.internal.Named ...
    & smms.mixin.Drawable
  %% JOINT
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Px1 array of joint's zero i.e., home position values
    HomePosition (:, 1) double = zeros(0, 1)
    
    % Px2 array of [ MIN(:) , MAX(:) ] positions limits of joint
    PositionLimits (:, 2) double = zeros(0, 2)
    
  end
  
  
  
  %% READ-ONLY PUBLIC PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    % Body object associated to this joint
    Body (1, 1)
    
    % Number of position DoF
    PositionNumber (1, 1) double = 0
    
    % Number of velocity DoF
    VelocityNumber (1, 1) double = 0
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent ) % , SetAccess = {?smms.internal.InternalAccess} )
    
    % parent(i) -> joint-left(i) Left_TForm
    ParentToJointTransform (4, 4) double
    % joint-left(i) -> parent(i) LeftInv_TForm
    JointToParentTransform (4, 4) double
    
    % body(i) -> joint+right(i) RightInv_TForm
    BodyToJointTransform (4, 4) double
    % joint+right(i) -> body(i) Right_TForm
    JointToBodyTransform (4, 4) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Hidden, SetAccess = {?smms.internal.InternalAccess} )
    
    % parent(i) -> joint-left(i)
    % ParentToJointTransform
    Left_TForm     (4, 4) double = eye(4, 4)
    Left_Ad        (6, 6) double = eye(6, 6)
    
    % joint-left(i) -> parent(i)
    % JointToParentTransform
    LeftInv_TForm  (4, 4) double = eye(4, 4)
    LeftInv_Ad     (6, 6) double = eye(6, 6)
    
    % body(i) -> joint-right(i)
    % BodyToJointTransform
    RightInv_TForm (4, 4) double = eye(4, 4)
    RightInv_Ad    (6, 6) double = eye(6, 6)
    
    % joint-right(i) -> body(i)
    % JointToBodyTransform
    Right_TForm    (4, 4) double = eye(4, 4)
    Right_Ad       (6, 6) double = eye(6, 6)
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.ParentToJointTransform(obj, v)
      %% SET.PARENTTOJOINTTRANSFORM
      
      
      
      obj.Left_TForm    = v;
      obj.LeftInv_TForm = tform2inv(obj.Left_TForm);
      
      obj.Left_Ad       = Ad(obj.Left_TForm);
      obj.LeftInv_Ad    = Ad(obj.LeftInv_TForm);
      
    end


    function set.JointToParentTransform(obj, v)
      %% SET.JOINTTOPARENTTRANSFORM
      
      
      
      obj.LeftInv_TForm = v;
      obj.Left_TForm    = tform2inv(obj.LeftInv_TForm);
      
      obj.LeftInv_Ad    = Ad(obj.LeftInv_TForm);
      obj.Left_Ad       = Ad(obj.Left_TForm);
      
    end


    function set.JointToBodyTransform(obj, v)
      %% SET.JOINTTOBODYTRANSFORM
      
      
      
      obj.Right_TForm    = v;
      obj.RightInv_TForm = tform2inv(v);
      
      obj.Right_Ad       = Ad(obj.Right_TForm);
      obj.RightInv_Ad    = Ad(obj.RightInv_TForm);
      
    end


    function set.BodyToJointTransform(obj, v)
      %% SET.BODYTOJOINTTRANSFORM
      
      
      
      obj.RightInv_TForm = v;
      obj.Right_TForm    = tform2inv(v);
      
      obj.RightInv_Ad    = Ad(obj.RightInv_TForm);
      obj.Right_Ad       = Ad(obj.Right_TForm);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.ParentToJointTransform(obj)
      %% PARENTTOJOINTTRANSFORM
      
      
      
      v = obj.Left_TForm;
      
    end
    
    
    function v = get.JointToParentTransform(obj)
      %% GET.JOINTTOPARENTTRANSFORM
      
      
      
      v = obj.LeftInv_TForm;
      
    end
    
    
    function v = get.JointToBodyTransform(obj)
      %% GET.JOINTTOBODYTRANSFORM
      
      
      
      v = obj.Right_TForm;
      
    end
    
    
    function v = get.BodyToJointTransform(obj)
      %% GET.BODYTOJOINTTRANSFORM
      
      
      
      v = obj.RightInv_TForm;
      
    end
    
  end
  
  
  
  %% KINEMATICS MHETODS
  methods ( Sealed )
    
    function T = tform(obj, q)
      %% TFORM
      
      
      
      setup(obj);
      
      T = tformImpl(obj, q);
      
    end
    
    
    function [T, eta, etadot] = forwardRNEA(obj, varargin)
      %% FORWARDRNEA
      %
      % FORWARDRNEA(JOINT, XQ)
      %
      % Inputs:
      % 
      %   JOINT                   Joint object.
      %
      %   XQ                      XQ = { Q , QDOT , QDDOT }
      
      
      
      narginchk(1, 2);
      
      setup(obj);
      
      xq = validateInputForwardRNEA(obj, varargin{:});
      
      % Go through the joint
      [T, eta, etadot] = forwardRNEAImpl(obj, xq);
      
      % Calculate transformation: joint(i)-right -> joint(i)-left -> parent(i)
%       T = tformmul( ...
%             obj.LeftInv_TForm ...
%           , T_R2L ...
%         );
      
    end
    
    
    function [F0, Qa] = backwardRNEA(obj, varargin)
      %% BACKWARDRNEA Calculate the joint's local force transport
      %
      % [FP, QA] = BACKWARDRNEA(JOINT, X1, XQ, F1)
      %
      % Inputs:
      % 
      %   JOINT                   Joint object.
      %
      %   X1                      X1 = { T1 , ETA1 , ETA1DOT }
      %
      %   XQ                      XQ = {  Q , QDOT , QDDOT   }
      %
      %   F1                      F1
      
      
      
      narginchk(1, 4);
      
      setup(obj);
      
      [x1, xq, F1] = validateInputBackwardRNEA(obj, varargin{:});
      
      % Project forces through joint
      [F0, Qa] = backwardRNEAImpl( ...
          obj ...
        , x1 ...
        , xq ...
        , F1 ...
      );
      
%       % Transform forces from joint-left to parent joint
%       Fp = permute(obj.Left_Ad, [2, 1, 3]) * F0;
      
    end
    
    
    function [vzeta, veta, vetadot] = tangentForwardRNEA(obj, varargin)
      %% TANGENTFORWARDRNEA
      %
      % [VZETA, VETA, VETADOT] = TANGENTFORWARDRNEA(JOINT, XQ, VXQ)
      %
      % Inputs:
      % 
      %   JOINT                   Joint object.
      %
      %   XQ                      XQ  = {  Q ,  QDOT ,  QDDOT }
      %
      %   VXQ                     VXQ = { VQ , VQDOT , VQDDOT }
      
      
      
      narginchk(1, 3);
      
      setup(obj);
      
      [xq, vxq] = validateInputForwardRNEA(obj, varargin{:});
      
      [vzeta, veta, vetadot] = tangentForwardRNEAImpl( ...
          obj ...
        , xq ...
        , vxq ...
      );
      
    end
    
    
    function [vF0, vQa] = tangentBackwardRNEA(obj, varargin)
      %% TANGENTBACKWARD
      %
      % [VF0, VQA] = BACKWARDRNEA(JOINT, X1, XQ, F1, VX1, VQ, VF1)
      %
      % Inputs:
      % 
      %   JOINT                   Joint object.
      %
      %   X1                      X1 = { T1 , ETA1 , ETA1DOT }
      %
      %   XQ                      XQ = {  Q , QDOT , QDDOT   }
      %
      %   F1                      F1
      %
      %   VX1                     VX1 = { VZETA1 , VETA1 , VETA1DOT }
      %
      %   VXQ                     VXQ = { VQ     , VQDOT , VQDDOT   }
      %
      %   VF1                     VF1
      
      
      
      narginchk(1, 7);
      
      setup(obj);
      
      [x1, xq, F1, vx1, vq1, vF1] = validateInputBackwardRNEA(obj, varargin{:});
      
      % Project forces backwards through joint: F1 -> F0
      [vF0, vQa] = tangentBackwardRNEAImpl( ...
          obj ...
        , x1 ...
        , xq ...
        , F1 ...
        , vx1 ...
        , vq1 ...
        , vF1 ...
      );
      
%       % Transform forces on left side of joint in parent frame to forces on
%       % parent body in parent frame
%       vFp = permute(obj.Left_Ad, [2, 1, 3]) * vF0;
      
    end
    
    
    function q = configurationHome(obj, n)
      %% CONFIGURATIONHOME
      
      
      
      setup(obj);
      
      % CONFIGURATIONHOME(OBJ)
      if nargin < 2 || isempty(n)
        n = 1;
      end
      
      q = repmat(obj.HomePosition, [1, n]);
      
    end
    
    
    function q = configurationZeros(obj, n)
      %% CONFIGURATIONZEROS
      
      
      
      setup(obj);
      
      % CONFIGURATIONZEROS(OBJ)
      if nargin < 2 || isempty(n)
        n = 1;
      end
      
      q = scaleConfiguration(obj, configurationZerosImpl(obj, n));
      
    end
    
    
    function q = configurationRand(obj, n)
      %% CONFIGURATIONRAND
      
      
      
      setup(obj);
      
      % CONFIGURATIONRAND(OBJ)
      if nargin < 2 || isempty(n)
        n = 1;
      end
      
      % Uniformly distributed random numbers within the range of position limits
      q = scaleConfiguration(obj, configurationRandImpl(obj, n));
      
    end
    
    
    function q = configurationRandn(obj, n)
      %% CONFIGURATIONRANDN
      
      
      
      setup(obj);
      
      % CONFIGURATIONRANDN(OBJ)
      if nargin < 2 || isempty(n)
        n = 1;
      end
      
      % Normally distributed random numbers in the position limits
      q = scaleConfiguration(obj, configurationRandnImpl(obj, n));
      
    end
    
  end
  
  
  
  %% INTERNAL FINAL METHODS
  methods ( Sealed, Access = protected )
    
    function hp = drawImpl(obj, ax, q, varargin)
      %% DRAWIMPL
      
      
      
      % Group of components
      hp = hggroup( ...
          ax ...
        , 'Tag', obj.Name ...
      );
      
      hl = hggroup( ...
          ax ...
        , 'Parent', hp ...
        , 'Tag', 'LeftSide' ...
      );
      hd = hggroup( ...
          ax ...
        , 'Parent', hp ...
        , 'Tag', 'Deformation' ...
      );
      hr = hgtransform( ...
          ax ...
        , 'Parent', hp ...
        , 'Tag', 'RightSide' ...
        , 'Matrix', tform(obj, q) ...
      );
      
      % For now, just draw the two coordinate frames of left and right side
      Dl = eye(3, 3);
      hd_l = gobjects(1, 3);
      hd_r = gobjects(1, 3);
      for id = 1:3
        % Left side coordinate axis
        hd_l(id) = quiver3( ...
            ax ...
          , 0, 0, 0 ...
          , Dl(1,id), Dl(2,id), Dl(3,id) ...
          , 'Color', Dl(:,id) ...
          , 'LineStyle', '--' ...
          , 'AutoScale', 'off' ...
        );
        
        hd_r(id) = quiver3( ...
            ax ...
          , 0, 0, 0 ...
          , Dl(1,id), Dl(2,id), Dl(3,id) ...
          , 'Color', Dl(:,id) ...
          , 'LineStyle', '-' ...
          , 'AutoScale', 'off' ...
        );
        
      end
      
      hd_d = drawDeformation(obj, ax, q, varargin{:});
      
      set(hd_d, 'Parent', hd);
      set(hd_l, 'Parent', hl);
      set(hd_r, 'Parent', hr);
      
    end
    
    
    function redrawImpl(obj, h, q, varargin)
      %% REDRAWIMPL
      
      
      % Simply update the transformation of the joint's right side
      set(findobj(h, 'Tag', 'RightSide'), 'Matrix', tform(obj, q));
      
      % And redraw the deformation drawing
      redrawDeformationImpl(obj, findobj(h, 'Tag', 'Deformation'), q, varargin{:});
      
    end
    
    
    function hp = drawDeformation(obj, ax, q, varargin)
      %% DRAWDEFORMATION
      
      
      hp_ = drawDeformationImpl(obj, ax, q, varargin{:});
      
      if ~isa(hp_, 'hggroup')
        hp = hggroup(ax, 'Tag', 'Deformation');
        set(hp_, 'Parent', hp);
        
      else
        hp = hp_;
        
      end
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function q = scaleConfiguration(obj, qf)
      %% SCALECONFIGURATION
      
      
      
      % Get lower and upper position limits
      a = obj.PositionLimits(:,1);
      b = obj.PositionLimits(:,2);
      
      % Per definition, position limit ranges that include -Inf or +Inf are
      % mapped onto the interval [ -1 , B ], [ A , +1 ], or [ -1 , +1 ],
      % respectively
      a(isinf(abs(a))) = -1;
      b(isinf(abs(b))) = +1;
      
      % Limit interpolation values to lie in range [-1, 1]
      qf = limit(qf, -1.0, +1.0);
      
      % Linear interpolation on the interval [ A , B ] for the given range of Q
      q = (1 - qf) .* a + qf .* b;
      
    end
    
    
    function hp = drawDeformationImpl(obj, ax, q, varargin)
      %% DRAWDEFORMATIONIMPL
      
      
      hp = hggroup( ...
          ax ...
        , 'Tag', 'Deformation' ...
      );
      
    end
    
    
    function redrawDeformationImpl(obj, h, q, varargin)
      %% REDRAWDEFORMATIONIMPL
      
      
    end
    
    
    [q, qdot, qddot] = validateInputForwardRNEA(obj, varargin)
    
    
    [T1, eta1, eta1dot, q, qdot, qddot, F1] = validateInputBackwardRNEA(obj, varargin)
    
    
    [vq, vqdot, vqddot] = validateInputTangentForwardRNEA(obj, varargin)
    
    
    [vzeta1, veta1, veta1dot, vq, vqdot, vqddot, vF1] = validateInputTangentBackwardRNEA(obj, varargin)
    
    
  end
  
  
  
  %% ABSTRACT CONFIGURATION METHODS
  methods ( Access = protected )
    
    function q = configurationZerosImpl(obj, n)
      %% CONFIGURATIONZEROSIMPL
      
      
      
      q = zeros(obj.PositionNumber, n);
      
    end
    
    
    function q = configurationRandImpl(obj, n)
      %% CONFIGURATIONRANDIMPL
      
      
      
      q = rand(obj.PositionNumber, n);
      
    end
    
    
    function q = configurationRandnImpl(obj, n)
      %% CONFIGURATIONRANDNIMPL
      
      
      
      q = randn(obj.PositionNumber, n);
      
    end
    
  end
  
  
  
  %% ABSTRACT KINEMATICS METHODS
  methods ( Abstract, Access = protected ) 
    
    T = tformImpl(obj, q);
    
    [T, eta, etadot] = forwardRNEAImpl(obj, q, qdot, qddot);
    
    [F0, Qa] = backwardRNEAImpl(obj, T1, eta1, eta1dot, q, qdot, qddot, F1);
    
    [vT, veta, vetadot] = tangentForwardRNEAImpl(obj, q, qdot, qddot, vq, vqdot, vqddot);
    
    [vF0, vQa] = tangentBackwardRNEAImpl(obj, q, qdot, qddot, F1, vq, vqdot, vqddot, vF1);
    
  end
  
end
