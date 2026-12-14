import { LunaIndicatorPosition, LunaTabBarOptions } from './LunaTabBarOptions';

/** 所有预设使用 common_ui 的浅深色资源，不依赖宿主或音乐业务。 */
export function getDefaultPreset(): LunaTabBarOptions {
  const options = new LunaTabBarOptions();
  options.selectedFontWeight = FontWeight.Medium;
  options.itemMargin = { top: 8, bottom: 8, left: 12, right: 12 };
  return options;
}

export function getMusicAppPreset(): LunaTabBarOptions {
  const options = getDefaultPreset();
  options.indicatorWidth = 24;
  options.indicatorHeight = 4;
  return options;
}

export function getAnimatedWidthPreset(): LunaTabBarOptions {
  const options = getDefaultPreset();
  options.allowIndicatorWidthChange = true;
  options.indicatorWidth = 16;
  options.indicatorHeight = 3;
  return options;
}

export function getCenteredIndicatorPreset(): LunaTabBarOptions {
  const options = getDefaultPreset();
  options.indicatorPosition = LunaIndicatorPosition.CENTER;
  return options;
}

export function getTopIndicatorPreset(): LunaTabBarOptions {
  const options = getDefaultPreset();
  options.indicatorPosition = LunaIndicatorPosition.TOP;
  options.indicatorMargin = { top: 0, bottom: 10 };
  return options;
}

export function getNoIndicatorPreset(): LunaTabBarOptions {
  const options = getDefaultPreset();
  options.isHideIndicator = true;
  return options;
}

export function getEqualWidthPreset(): LunaTabBarOptions {
  const options = getDefaultPreset();
  options.isSameWidthWithItem = true;
  return options;
}

export function getRoundedTabPreset(): LunaTabBarOptions {
  const options = getNoIndicatorPreset();
  options.selectedItemBackgroundColor = $r('app.color.card_background');
  options.itemBorder = { radius: 16, width: 0 };
  options.selectedItemBorder = { radius: 16, width: 0 };
  return options;
}
