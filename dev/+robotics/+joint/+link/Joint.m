classdef Joint < handle ...
    & matlab.mixin.Heterogeneous ...
  %% JOINT
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    % Code of this joint
    Code char
    
    % Number of degrees of freedom of joint
    NQ (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Joint(varargin)
      %% JOINT
      
      
      
      % Call parent constructor
      obj@handle();
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.Joint.inputParser() ...
        , varargin{:} ...
      );
      
      % Assign properties of this class
      obj.Code = args.Code;
      obj.NQ   = args.NQ;
      
    end
    
  end
  
  
  
  %% STATIC PROTECTED METHODS
  methods ( Static, Access = protected )
    
    function [args, vargs, nargs] = parse(ip, varargin)
      %% PARSE
      
      
      
      narginchk(1, Inf);
      nargoutchk(0, 3);
      
      parse(ip, varargin{:});
      
      args  = ip.Results;
      vargs = ip.Unmatched;
      nargs = numel(fieldnames(args));
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      addParameter(ip, 'Code', 'joint');
      addParameter(ip, 'NQ', []);
      
      ip.FunctionName    = 'robotics.joint.link.Joint';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
