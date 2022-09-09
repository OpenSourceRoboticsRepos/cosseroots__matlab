classdef ( Abstract ) TiledTestCase < matlab.unittest.TestCase
  %% TILEDTESTCASE
  
  
  
  %% INTERNAL PROPERTIES
  properties ( SetAccess = protected )
    
    % Figure object
    Figure
    
    % Tiled layout
    Layout
    
    % Current axes
    Axes
    
  end
  
  
  
  %% SETUP OF CLASS
  methods ( TestClassSetup )
    
    function makeFigure(obj)
      %% MAKEFIGURE
      
      
      
      obj.Figure = figure('Visible', 'off', 'Name', class(obj));
      obj.Layout = tiledlayout(obj.Figure, 'flow');
      
    end
    
  end
  
  
  
  %% SETUP OF METHOD
  methods ( TestMethodSetup )
    
    function makeAxes(obj)
      %% MAKEAXES
      
      
      
      obj.Axes = nexttile(obj.Layout);
      
    end
    
  end
  
  
  
  %% TEARDOWN OF CLASS
  methods ( TestClassTeardown )
    
    function showFigure(obj)
      %% SHOWFIGURE
      
      
      
      obj.Figure.Visible = 'on';
      drawnow();
      
    end
    
  end
  
end
