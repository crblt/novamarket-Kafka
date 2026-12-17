import great_expectations as gx
import pandas as pd


def _simple(valeur):
    return valeur.item() if hasattr(valeur, "item") else valeur


def controles(source, champ_id, candidats):
    contexte = gx.get_context(mode="ephemeral")
    lot_def = (
        contexte.data_sources.add_pandas(name="novamarket")
        .add_dataframe_asset(name=source)
        .add_batch_definition_whole_dataframe(name="lot")
    )
    tableau = pd.DataFrame({
        champ_id: [ligne["data"][champ_id] for ligne in candidats]
    }, dtype="object")
    lot = lot_def.get_batch(batch_parameters={"dataframe": tableau})

    regles = [
        ("lot_non_vide",
         gx.expectations.ExpectTableRowCountToBeBetween(min_value=1)),
        ("identifiants_uniques",
         gx.expectations.ExpectColumnValuesToBeUnique(column=champ_id)),
    ]
    resultats = []
    for nom, expectation in regles:
        resultat = lot.validate(expectation,
                                result_format={"result_format": "COMPLETE"})
        details = resultat.result or {}
        exemples = []
        for valeur in details.get("partial_unexpected_list", []) or []:
            valeur = _simple(valeur)
            if valeur not in exemples:
                exemples.append(valeur)
            if len(exemples) == 5:
                break
        nombre = details.get("unexpected_count")
        resultats.append({
            "name": nom,
            "success": bool(resultat.success),
            "observed": _simple(details.get("observed_value")),
            "unexpected_count": None if nombre is None else int(nombre),
            "examples": exemples,
        })
    return resultats
