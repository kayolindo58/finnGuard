from sklearn.metrics import (
    accuracy_score,
    classification_report,
    confusion_matrix,
    precision_score,
    recall_score,
    f1_score,
    roc_auc_score,
)

from ml.credit.train import train


def evaluate():

    model, X_test, y_test = train()

    predictions = model.predict(X_test)

    probabilities = model.predict_proba(X_test)[:, 1]

    print("\n===== MODEL EVALUATION =====")

    print(
        "Accuracy:",
        round(accuracy_score(y_test, predictions), 4),
    )

    print(
        "Precision:",
        round(
            precision_score(
                y_test,
                predictions,
                zero_division=0,
            ),
            4,
        ),
    )

    print(
        "Recall:",
        round(
            recall_score(
                y_test,
                predictions,
                zero_division=0,
            ),
            4,
        ),
    )

    print(
        "F1-score:",
        round(
            f1_score(
                y_test,
                predictions,
                zero_division=0,
            ),
            4,
        ),
    )

    print(
        "ROC-AUC:",
        round(
            roc_auc_score(y_test, probabilities),
            4,
        ),
    )

    print("\nClassification report:")

    print(
        classification_report(
            y_test,
            predictions,
            labels=[0, 1],
            target_names=["good", "bad"],
            zero_division=0,
        )
    )

    print("\nConfusion matrix:")

    print(
        confusion_matrix(
            y_test,
            predictions,
            labels=[0, 1],
        )
    )


if __name__ == "__main__":
    evaluate()