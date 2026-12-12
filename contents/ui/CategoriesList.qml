import QtQuick
import QtQml.Models
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid

Item { // the categories list

    visible: categoriesModel.count > 0

    Rectangle {
        height: parent.height
        width: categoriesSidebarWidth
        color: Qt.rgba(Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b, Plasmoid.configuration.categoriesTransparency)
        visible: Plasmoid.configuration.showCategoriesBackground
    }

    PlasmaComponents.ScrollView {

        anchors.fill: parent
        PlasmaComponents.ScrollBar.horizontal.policy: PlasmaComponents.ScrollBar.AlwaysOff

        ListView {

            id: categoriesList

            width: categoriesSidebarWidth
            height: parent.height

            model: ObjectModel {
                id: categoriesModel
            }

            // only add some fancy spacing between the buttons if they are only icons.
            //spacing: showCategoriesIcon ? Kirigami.Units.iconSizes.small : 0

            // the following lines help maintaining consistency in highlighting with respect to whatever you have set in your Plasma Style. (This is taken from ItemGridDelegate.qml)
            highlight: Item {
                width: categoriesSidebarWidth
                PlasmaExtras.Highlight { // a square when there is only an icon
                    hovered: true
                    anchors.centerIn: parent
                    width: parent.width
                    height: Math.min(parent.height, root.categoryIconSize + 2 * Kirigami.Units.largeSpacing)
                }
            }
            clip: true
            snapMode: ListView.SnapToItem
            boundsBehavior: Flickable.StopAtBounds
            highlightFollowsCurrentItem: true
            highlightMoveDuration: 0

            RowScroller {
                id: rowScroller
                view: categoriesList
                step: root.rowHeight // two categories, the height of a row of applications
            }

            WheelHandler {
                target: null
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => rowScroller.scroll(event)
            }

            CategoryButtonFactory {
                id: factory
            }

            Connections {
                id: rootModelCategoryConnections
                target: rootModel

                function onCountChanged() { // make sure categories are only updated when rootModel really changes (to avoid repeating the same calculation when it's not needed)
                    categoriesList.updateCategories()
                }
            }

            function updateCategories() { // build categoriesModel

                function addToModel(modelKey, indexInCategoriesModel) { // generic append function
                    const object = factory.createCategoryButton(modelKey, indexInCategoriesModel)
                    categoriesModel.append(object)
                    object.changeCategoryRequested.connect(changeCategory)
                }

                function addFavoritesToModel() {
                    // manually create favorites category button (because this info cannot be reached with the rest of the tools)
                    const object = factory.createHandmadeCategoryButton(-1, i18n("Favorites"), "favorite")
                    categoriesModel.append(object)
                    object.changeCategoryRequested.connect(changeCategory)
                }

                function changeCategory(key) {
                    searchField.unfocus()
                    root.selectCategory(key)
                }

                function addMetaCategoriesToModel() { // sui generis append function to add hard-coded categories (Favorites, Recent Docs, Recent Apps)
                    addToModel(1, -2) // add recent documents
                    addToModel(0, -3) // add recent applications
                }


                categoriesModel.clear() // preemptive action

                if (!showCategories) return

                var categoryStartIndex = rootModel.showRecentDocs + rootModel.showRecentApps // rootModel adds recent docs and recent apps to the very start of it. We skip these metacategories (if they are to be present) to add them right after "All applications".
                var categoryEndIndex = rootModel.count


                addToModel(categoryStartIndex, categoryStartIndex) // manually add "All apps" category (to make sure the meta-categories & favorites are added right after it)
                addFavoritesToModel()
                addMetaCategoriesToModel()
                for (let i = categoryStartIndex + 1; i < categoryEndIndex; i++) // add the rest of "normal" categories
                    if (rootModel.modelForRow(i)) // Plasma 6 places a separator, which has no model, after "All applications"
                        addToModel(i, i)

                // visual band-aid that corrects a way ListView could start visually collapsing items
                for(let step=0; step < categoriesList.count; step++) {
                    categoriesList.positionViewAtIndex(step, ListView.Visible)
                }
                categoriesList.positionViewAtBeginning()
                categoriesList.highlightCurrentCategory()
            }

            function highlightCurrentCategory() {
                currentIndex = -1
                for (let i = 0; i < categoriesModel.count; i++) {
                    const button = categoriesModel.get(i)
                    if (button.shown && button.appsGridModelKey === root.currentCategory) currentIndex = i
                }
            }

            Connections {
                target: root
                function onCurrentCategoryChanged() { categoriesList.highlightCurrentCategory() }
            }

        }
    }

    function updateCategories() {
        categoriesList.updateCategories()
    }

    function stepCategory(step) { // move to the next (1) or previous (-1) category shown in the sidebar
        for (let i = categoriesList.currentIndex + step; i >= 0 && i < categoriesModel.count; i += step) {
            const button = categoriesModel.get(i)
            if (button.shown) {
                searchField.unfocus()
                root.selectCategory(button.appsGridModelKey)
                return
            }
        }
    }

    function positionViewAtBeginning() {
        categoriesList.positionViewAtBeginning()
    }
}
